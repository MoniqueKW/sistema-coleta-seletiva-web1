import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';
import 'package:coleta_seletiva_front/core/utils/telefone.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/features/pontos/pages/materiais_ponto_page.dart';
import 'package:coleta_seletiva_front/features/materiais/services/material_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/pontos/services/ponto_coleta_service.dart';
import 'package:coleta_seletiva_front/features/pontos/models/pagina_pontos.dart';

class PontosPage extends StatefulWidget {
  // preenchidos só na visão do administrador
  final Widget Function(
    PontoColeta ponto,
    VoidCallback recarregar,
    Widget botaoMateriais,
  )? acoes;
  final Future<bool> Function()? novo;

  const PontosPage({super.key, this.acoes, this.novo});

  @override
  State<PontosPage> createState() => _PontosPageState();
}

class _PontosPageState extends State<PontosPage> {
  final PontoColetaService _service = PontoColetaService();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _municipioController = TextEditingController();
  final TextEditingController _bairroController = TextEditingController();
  late Future<PaginaPontos> _pontosFuture;
  bool? _recolhimentoDomiciliar;
  int? _idMaterial;
  late final _materiais = MaterialService()
      .listar('', 0, soAtivos: true, tamanho: 100);
  int _paginaAtual = 0;
  bool get _admin => widget.acoes != null;
  // público vê só ativos; administrador começa vendo todos
  late String? _situacao = _admin ? null : 'ATIVO';
  final int _tamanhoPagina = 20;

  @override
  void initState() {
    super.initState();
    _pontosFuture = _service.listar(
      situacao: _situacao,
      pagina: _paginaAtual,
      tamanho: _tamanhoPagina,
    );
  }

  void _buscarPontos() {
    _paginaAtual = 0;
    setState(() {
      _pontosFuture = _service.listar(
        nome: _nomeController.text,
        municipio: _municipioController.text,
        bairro: _bairroController.text,
        situacao: _situacao,
        recolhimentoDomiciliar: _recolhimentoDomiciliar,
        idMaterial: _idMaterial,
        pagina: _paginaAtual,
        tamanho: _tamanhoPagina,
      );
    });
  }

  void _irParaPagina(int pagina) {
    setState(() {
      _paginaAtual = pagina;

      _pontosFuture = _service.listar(
        nome: _nomeController.text,
        municipio: _municipioController.text,
        bairro: _bairroController.text,
        situacao: _situacao,
        recolhimentoDomiciliar: _recolhimentoDomiciliar,
        idMaterial: _idMaterial,
        pagina: _paginaAtual,
        tamanho: _tamanhoPagina,
      );
    });
  }

  void _limparFiltros() {
    _nomeController.clear();
    _municipioController.clear();
    _bairroController.clear();
    _recolhimentoDomiciliar = null;
    _idMaterial = null;
    _situacao = _admin ? null : 'ATIVO';

    _buscarPontos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_admin ? 'Gerenciar pontos' : 'Pontos de coleta'),
      ),
      floatingActionButton: widget.novo == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                if (await widget.novo!()) _irParaPagina(_paginaAtual);
              },
              icon: const Icon(Icons.add),
              label: const Text('Cadastrar'),
            ),
      // filtros e resultados rolam juntos, como uma página só
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(child: _buildFiltros()),
        ],
        body: FutureBuilder<PaginaPontos>(
              future: _pontosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Não foi possível carregar os pontos de coleta.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _buscarPontos,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final pagina = snapshot.data!;
                final pontos = pagina.conteudo;
                if (pontos.isEmpty) {
                  return const Center(
                    child: Text('Nenhum ponto de coleta encontrado.'),
                  );
                }

                return ListView(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, _admin ? 88 : 20),
                  children: [
                    ...pontos.map((ponto) {
                      return Card(
                        elevation: 1,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: Color(0xFFE4EBE6)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      ponto.nome,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.darkGreen,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondaryColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      ponto.situacao == 'ATIVO'
                                          ? 'Ativo'
                                          : 'Inativo',
                                      style: const TextStyle(
                                        color: AppTheme.primaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              _infoRow(
                                Icons.location_on_outlined,
                                '${ponto.logradouro}, ${ponto.numero}'
                                '${ponto.complemento != null ? ', ${ponto.complemento}' : ''}',
                              ),
                              const SizedBox(height: 10),
                              _infoRow(
                                Icons.location_city_outlined,
                                '${ponto.bairro} - ${ponto.municipio}/${ponto.uf}',
                              ),
                              const SizedBox(height: 10),
                              _infoRow(
                                Icons.markunread_mailbox_outlined,
                                'CEP: ${formatarCep(ponto.cep)}',
                              ),
                              if (ponto.horarios != null) ...[
                                const SizedBox(height: 10),
                                _infoRow(Icons.access_time, ponto.horarios!),
                              ],
                              if (ponto.contato != null) ...[
                                const SizedBox(height: 10),
                                _infoRow(Icons.phone_outlined, formatarTelefone(ponto.contato!)),
                              ],
                              // só administrador: informação fica acima do traço
                              if (_admin) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    ponto.recolhimentoDomiciliar
                                        ? Icons.check_circle_outline
                                        : Icons.info_outline,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      ponto.recolhimentoDomiciliar
                                          ? 'Realiza recolhimento domiciliar'
                                          : 'Não realiza recolhimento domiciliar',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(color: Color(0xFFE4EBE6)),
                                widget.acoes!(
                                  ponto,
                                  () => _irParaPagina(_paginaAtual),
                                  _botaoMateriais(ponto),
                                ),
                              ] else ...[
                                // compensa o recuo do botão para alinhar os ícones
                                Transform.translate(
                                  offset: const Offset(-12, 0),
                                  child: _botaoMateriais(ponto),
                                ),
                              const SizedBox(height: 16),
                              const Divider(color: Color(0xFFE4EBE6)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    ponto.recolhimentoDomiciliar
                                        ? Icons.check_circle_outline
                                        : Icons.info_outline,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      ponto.recolhimentoDomiciliar
                                          ? 'Realiza recolhimento domiciliar'
                                          : 'Não realiza recolhimento domiciliar',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 8),

                    // Controles de paginação
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: pagina.primeira
                              ? null
                              : () => _irParaPagina(_paginaAtual - 1),
                          icon: const Icon(Icons.chevron_left),
                          color: AppTheme.primaryColor,
                        ),
                        Text(
                          'Página ${pagina.paginaAtual + 1} de ${pagina.totalPaginas}',
                          style: const TextStyle(
                            color: AppTheme.darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          onPressed: pagina.ultima
                              ? null
                              : () => _irParaPagina(_paginaAtual + 1),
                          icon: const Icon(Icons.chevron_right),
                          color: AppTheme.primaryColor,
                        ),
                      ],
                    ),

                    Center(
                      child: Text(
                        '${pagina.totalElementos} pontos encontrados',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                );
              },
        ),
      ),
    );
  }

  Widget _botaoMateriais(PontoColeta ponto) {
    return TextButton.icon(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MateriaisPontoPage(
            idPonto: ponto.idPonto,
            nomePonto: ponto.nome,
          ),
        ),
      ),
      icon: const Icon(Icons.recycling),
      label: Text(
        _admin ? 'Gerenciar materiais aceitos' : 'Materiais aceitos',
      ),
    );
  }

  Widget _buildFiltros() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        children: [
          TextField(
            controller: _nomeController,
            decoration: const InputDecoration(
              labelText: 'Nome do ponto de coleta',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (_) => _buscarPontos(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _municipioController,
            decoration: const InputDecoration(
              labelText: 'Município',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            onSubmitted: (_) => _buscarPontos(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bairroController,
            decoration: const InputDecoration(
              labelText: 'Bairro',
              prefixIcon: Icon(Icons.map_outlined),
            ),
            onSubmitted: (_) => _buscarPontos(),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<bool?>(
            initialValue: _recolhimentoDomiciliar,
            decoration: const InputDecoration(
              labelText: 'Recolhimento domiciliar',
              prefixIcon: Icon(Icons.local_shipping_outlined),
            ),
            items: const [
              DropdownMenuItem<bool?>(
                value: null,
                child: Text('Todos os pontos'),
              ),
              DropdownMenuItem<bool?>(
                value: true,
                child: Text('Realiza recolhimento'),
              ),
              DropdownMenuItem<bool?>(
                value: false,
                child: Text('Não realiza recolhimento'),
              ),
            ],
            onChanged: (valor) {
              setState(() {
                _recolhimentoDomiciliar = valor;
              });
            },
          ),
          const SizedBox(height: 12),
          if (_admin) ...[
            DropdownButtonFormField<String?>(
              initialValue: _situacao,
              decoration: const InputDecoration(
                labelText: 'Situação',
                prefixIcon: Icon(Icons.toggle_on_outlined),
              ),
              items: const [
                DropdownMenuItem<String?>(value: null, child: Text('Todos')),
                DropdownMenuItem<String?>(value: 'ATIVO', child: Text('Ativos')),
                DropdownMenuItem<String?>(
                  value: 'INATIVO',
                  child: Text('Inativos'),
                ),
              ],
              onChanged: (valor) => setState(() => _situacao = valor),
            ),
            const SizedBox(height: 12),
          ],
          FutureBuilder(
            future: _materiais,
            builder: (context, snapshot) => DropdownButtonFormField<int?>(
              initialValue: _idMaterial,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Material aceito',
                prefixIcon: Icon(Icons.recycling),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Todos os materiais'),
                ),
                for (final m in snapshot.data?.itens ?? [])
                  DropdownMenuItem<int?>(value: m.id, child: Text(m.nome)),
              ],
              onChanged: (valor) => setState(() => _idMaterial = valor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _buscarPontos,
                  icon: const Icon(Icons.search),
                  label: const Text('Pesquisar'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: _limparFiltros,
                child: const Text('Limpar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String texto) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppTheme.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }
}
