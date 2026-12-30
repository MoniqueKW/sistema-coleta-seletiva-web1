import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/moradores/models/endereco.dart';
import 'package:coleta_seletiva_front/features/moradores/pages/enderecos_page.dart';
import 'package:coleta_seletiva_front/features/moradores/services/morador_service.dart';
import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';
import 'package:coleta_seletiva_front/features/pontos/services/ponto_coleta_service.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/services/solicitacao_service.dart';

class CriarSolicitacaoPage extends StatefulWidget {
  final int idMorador;
  final String nomeMorador;
  final Solicitacao? editar; // null: nova solicitação

  const CriarSolicitacaoPage({
    super.key,
    required this.idMorador,
    required this.nomeMorador,
    this.editar,
  });

  @override
  State<CriarSolicitacaoPage> createState() => _CriarSolicitacaoPageState();
}

class _CriarSolicitacaoPageState extends State<CriarSolicitacaoPage> {
  final _service = SolicitacaoService();
  final _form = GlobalKey<FormState>();
  final _observacoes = TextEditingController();
  final Map<int, TextEditingController> _quantidades = {};

  List<PontoColeta> _pontos = [];
  List<Endereco> _enderecos = [];
  List<MaterialDoPonto> _materiais = [];
  int? _idPonto;
  int? _idEndereco;
  bool _carregando = true;
  bool _carregandoMateriais = false;
  bool _enviando = false;
  String? _erroCarga;
  String? _erroMateriais;
  String? _erroEnvio;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _observacoes.dispose();
    for (final c in _quantidades.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Carrega os pontos que fazem recolhimento e os endereços do morador.
  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erroCarga = null;
    });
    try {
      final pontos = await PontoColetaService().listar(
        situacao: 'ATIVO',
        recolhimentoDomiciliar: true,
        tamanho: 100,
      );
      final enderecos =
          await MoradorService().enderecos(widget.idMorador, 0);
      if (!mounted) return;
      setState(() {
        _pontos = pontos.conteudo;
        _enderecos = enderecos.itens;
        _carregando = false;
      });
      await _preencher();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erroCarga = mensagemErro(e);
        _carregando = false;
      });
    }
  }

  /// Na edição, começa com o que já foi solicitado.
  Future<void> _preencher() async {
    final s = widget.editar;
    if (s == null || _idPonto != null) return;
    _observacoes.text = s.observacoes ?? '';
    // o ponto pode ter deixado de fazer recolhimento
    if (!_pontos.any((p) => p.idPonto == s.idPonto)) return;
    await _escolherPonto(s.idPonto);
    if (!mounted) return;
    setState(() {
      for (final i in s.itens) {
        _quantidades
            .putIfAbsent(i['idMaterial'], () => TextEditingController())
            .text = '${i['quantidadeEstimada']}';
      }
    });
  }

  Future<void> _escolherPonto(int? idPonto) async {
    if (idPonto == null) return;
    // outro ponto aceita outros materiais: descarta o que foi digitado
    for (final c in _quantidades.values) {
      c.clear();
    }
    setState(() {
      _idPonto = idPonto;
      _materiais = [];
      _carregandoMateriais = true;
      _erroMateriais = null;
      _erroEnvio = null;
    });
    try {
      final materiais = await _service.materiaisDoPonto(idPonto);
      // ignora a resposta se o usuário já trocou de ponto
      if (!mounted || _idPonto != idPonto) return;
      setState(() {
        _materiais = materiais;
        _carregandoMateriais = false;
      });
    } catch (e) {
      if (!mounted || _idPonto != idPonto) return;
      setState(() {
        _erroMateriais = mensagemErro(e);
        _carregandoMateriais = false;
      });
    }
  }

  bool _unidadeDePeca(String unidade) => const [
        'un', 'und', 'unid', 'unidade', 'unidades', 'pç', 'peça', 'peças',
      ].contains(unidade.trim().toLowerCase());

  num? _lerNumero(String texto) =>
      num.tryParse(texto.trim().replaceAll(',', '.'));

  String? _validarQuantidade(MaterialDoPonto m, String? texto) {
    if (texto == null || texto.trim().isEmpty) return null; // não incluído
    final valor = _lerNumero(texto);
    if (valor == null || valor <= 0) return 'Informe um número maior que zero';
    if (_unidadeDePeca(m.unidade) && valor % 1 != 0) {
      return 'Informe um número inteiro';
    }
    if (m.limite != null && valor > m.limite!) {
      return 'Máximo de ${m.limite} ${m.unidade}';
    }
    return null;
  }

  Future<void> _enviar() async {
    setState(() => _erroEnvio = null);
    if (!_form.currentState!.validate()) return;

    final quantidades = <int, num>{};
    for (final m in _materiais) {
      final valor = _lerNumero(_quantidades[m.id]?.text ?? '');
      if (valor != null) quantidades[m.id] = valor;
    }
    if (quantidades.isEmpty) {
      setState(() => _erroEnvio = 'Preencha a quantidade de um material.');
      return;
    }

    setState(() => _enviando = true);
    try {
      final observacoes = _observacoes.text.trim();
      final s = widget.editar;
      if (s != null) {
        await _service.editar(
          s.id,
          versao: s.versao,
          idPonto: _idPonto!,
          idEndereco: _idEndereco,
          observacoes: observacoes,
          quantidades: quantidades,
        );
        if (mounted) Navigator.pop(context);
        return;
      }
      final protocolo = await _service.criar(
        idMorador: widget.idMorador,
        idPonto: _idPonto!,
        idEndereco: _idEndereco!,
        observacoes: observacoes.isEmpty ? null : observacoes,
        quantidades: quantidades,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogo) => AlertDialog(
          title: const Text('Solicitação enviada'),
          content: SelectableText('Protocolo: $protocolo'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogo),
              child: const Text('Concluir'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erroEnvio = mensagemErro(e);
        _enviando = false;
      });
    }
  }

  Future<void> _abrirEnderecos() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EnderecosPage(
          idMorador: widget.idMorador,
          nomeMorador: widget.nomeMorador,
        ),
      ),
    );
    if (mounted) _carregar();
  }

  Widget _secao(String titulo) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Text(
          titulo,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGreen,
          ),
        ),
      );

  Widget _campoMaterial(MaterialDoPonto m) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: ValueKey('$_idPonto-${m.id}'),
          controller:
              _quantidades.putIfAbsent(m.id, () => TextEditingController()),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: '${m.nome} (${m.unidade})',
            helperText: [
              if (m.limite != null) 'Limite: ${m.limite} ${m.unidade}.',
              if (m.orientacao != null) 'Preparo: ${m.orientacao}',
            ].join(' '),
            helperMaxLines: 3,
            errorMaxLines: 2,
          ),
          validator: (v) => _validarQuantidade(m, v),
        ),
      );

  Widget _formulario() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _idPonto,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Ponto de coleta *'),
                  items: [
                    for (final p in _pontos)
                      DropdownMenuItem(
                        value: p.idPonto,
                        child: Text(
                          '${p.nome} - ${p.bairro}, ${p.municipio}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _enviando ? null : _escolherPonto,
                  validator: (v) => v == null ? 'Escolha um ponto' : null,
                ),
                if (_pontos.isEmpty)
                  const Text('Nenhum ponto faz recolhimento no momento.'),
                const SizedBox(height: 12),
                if (_enderecos.isEmpty)
                  OutlinedButton.icon(
                    onPressed: _abrirEnderecos,
                    icon: const Icon(Icons.add_home_outlined),
                    label: const Text('Cadastrar um endereço'),
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue: _idEndereco,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: widget.editar == null
                          ? 'Endereço do recolhimento *'
                          : 'Trocar endereço',
                      helperText: widget.editar == null
                          ? null
                          : 'Atual:\n${widget.editar!.endereco}',
                      helperMaxLines: 4,
                    ),
                    items: [
                      for (final e in _enderecos)
                        DropdownMenuItem(
                          value: e.id,
                          child: Text(
                            '${e.logradouro}, ${e.numero} - ${e.bairro}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => _idEndereco = v,
                    validator: (v) => v == null && widget.editar == null
                        ? 'Escolha um endereço'
                        : null,
                  ),
                _secao('Materiais'),
                if (_idPonto == null)
                  const Text('Escolha um ponto para ver os materiais aceitos.')
                else if (_carregandoMateriais)
                  const Center(child: CircularProgressIndicator())
                else if (_erroMateriais != null)
                  TextButton(
                    onPressed: () => _escolherPonto(_idPonto),
                    child: Text('$_erroMateriais Tentar novamente'),
                  )
                else if (_materiais.isEmpty)
                  const Text('Este ponto não tem materiais disponíveis.')
                else ...[
                  const Text('Preencha só o que você vai entregar.'),
                  const SizedBox(height: 12),
                  for (final m in _materiais) _campoMaterial(m),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _observacoes,
                  maxLength: 255,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Observações'),
                ),
                if (_erroEnvio != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _erroEnvio!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ElevatedButton(
                  onPressed: _enviando ? null : _enviar,
                  child: Text(_enviando
                      ? 'Enviando...'
                      : widget.editar == null
                          ? 'Enviar solicitação'
                          : 'Salvar alterações'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editar == null
            ? 'Solicitar recolhimento'
            : 'Editar solicitação'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _erroCarga != null
              ? Center(
                  child: TextButton(
                    onPressed: _carregar,
                    child: Text('$_erroCarga Tentar novamente'),
                  ),
                )
              : _formulario(),
    );
  }
}
