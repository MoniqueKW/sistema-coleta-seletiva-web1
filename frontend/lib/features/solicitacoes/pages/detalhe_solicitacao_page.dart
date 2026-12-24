import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/pages/criar_solicitacao_page.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/services/solicitacao_service.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/widgets/acoes_operador.dart';

typedef _Detalhe = ({Solicitacao solicitacao, String ponto, List historico});

class DetalheSolicitacaoPage extends StatefulWidget {
  final int id;
  final int? idOperador; // preenchido só na visão do operador

  const DetalheSolicitacaoPage({super.key, required this.id, this.idOperador});

  @override
  State<DetalheSolicitacaoPage> createState() => _DetalheSolicitacaoPageState();
}

class _DetalheSolicitacaoPageState extends State<DetalheSolicitacaoPage> {
  final _service = SolicitacaoService();
  late Future<_Detalhe> _futuro = _carregar();
  bool _cancelando = false;

  Future<_Detalhe> _carregar() async {
    final s = await _service.buscar(widget.id);
    return (
      solicitacao: s,
      ponto: await _service.nomeDoPonto(s.idPonto),
      historico: await _service.historico(s.id),
    );
  }

  void _recarregar() => setState(() {
        _futuro = _carregar();
      });

  Future<void> _editar(Solicitacao s) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CriarSolicitacaoPage(
          idMorador: s.idMorador,
          nomeMorador: Sessao.atual!.nome,
          editar: s,
        ),
      ),
    );
    if (mounted) _recarregar();
  }

  /// Pede o motivo (obrigatório) e confirma o cancelamento.
  Future<void> _cancelar() async {
    final form = GlobalKey<FormState>();
    var motivo = '';
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Cancelar solicitação?'),
        content: Form(
          key: form,
          child: TextFormField(
            maxLength: 255,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Motivo *'),
            onChanged: (v) => motivo = v.trim(),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Informe o motivo' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(dialogo, true);
            },
            child: const Text('Cancelar solicitação'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;

    setState(() => _cancelando = true);
    try {
      await _service.cancelar(
        widget.id,
        motivo,
        idOperador: widget.idOperador,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
      }
    }
    if (!mounted) return;
    _cancelando = false;
    _recarregar(); // mesmo com erro, a situação pode ter mudado
  }

  Widget _secao(String titulo, List<String> linhas) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGreen,
                ),
              ),
              for (final l in linhas)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l),
                ),
            ],
          ),
        ),
      );

  String _item(dynamic i) {
    final unidade = i['copiaUnidade'];
    final efetiva = i['quantidadeEfetiva'];
    return '${i['nomeMaterial']}: ${i['quantidadeEstimada']} $unidade estimado'
        '${efetiva == null ? '' : ', $efetiva $unidade recolhido'}';
  }

  String _evento(dynamic h) => [
        '${formatarDataHora(h['data'])} - '
            '${rotulosSituacao[h['situacaoNova']] ?? h['situacaoNova']}',
        'Por ${h['responsavel']}',
        if (h['motivo'] != null) h['motivo'],
        if (h['infoTentativa'] != null) 'Tentativa: ${h['infoTentativa']}',
      ].join('\n');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe da solicitação')),
      body: FutureBuilder<_Detalhe>(
        future: _futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _recarregar,
                child: Text(
                    '${mensagemErro(snapshot.error!)} Tentar novamente'),
              ),
            );
          }
          final d = snapshot.data!;
          final s = d.solicitacao;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _secao('${s.protocolo} - ${s.rotulo}', [
                      'Criada em ${formatarDataHora(s.dataCriacao)}',
                      if (s.dataAgendamento != null)
                        'Agendada para ${formatarDataHora(s.dataAgendamento)}',
                      if (s.dataConclusao != null)
                        'Concluída em ${formatarDataHora(s.dataConclusao)}',
                      'Ponto: ${d.ponto}',
                      if (s.observacoes != null)
                        'Observações: ${s.observacoes}',
                    ]),
                    _secao('Endereço', [s.endereco]),
                    _secao('Materiais', [for (final i in s.itens) _item(i)]),
                    _secao('Histórico',
                        [for (final h in d.historico) _evento(h)]),
                    if (widget.idOperador != null)
                      AcoesOperador(
                        solicitacao: s,
                        idOperador: widget.idOperador!,
                        aoMudar: _recarregar,
                      ),
                    // RN04: só o morador corrige, e antes do agendamento
                    if (s.situacao == 'SOLICITADA' &&
                        Sessao.atual?.perfil == Perfil.morador)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ElevatedButton(
                          onPressed: () => _editar(s),
                          child: const Text('Editar solicitação'),
                        ),
                      ),
                    // o administrador só consulta
                    if (s.podeCancelar && !Sessao.admin)
                      OutlinedButton(
                        onPressed: _cancelando ? null : _cancelar,
                        child: const Text('Cancelar solicitação'),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
