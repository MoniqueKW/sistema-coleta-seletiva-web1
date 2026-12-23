import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';

class ListaPaginada<T> extends StatefulWidget {
  final String titulo;
  final String? rotuloBusca;
  final Future<Pagina<T>> Function(String busca, int pagina) buscar;
  final Widget Function(T item, VoidCallback recarregar) item;
  final Future<bool> Function()? novo; // null: sem botão de cadastro
  final Widget Function(VoidCallback recarregar)? filtro;

  const ListaPaginada({
    super.key,
    required this.titulo,
    this.rotuloBusca,
    required this.buscar,
    required this.item,
    this.novo,
    this.filtro,
  });

  @override
  State<ListaPaginada<T>> createState() => _ListaPaginadaState<T>();
}

class _ListaPaginadaState<T> extends State<ListaPaginada<T>> {
  final _busca = TextEditingController();
  late Future<Pagina<T>> _futuro;
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    _futuro = widget.buscar('', 0);
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  void _carregar([int? pagina]) {
    if (!mounted) return;
    setState(() {
      _pagina = pagina ?? _pagina;
      _futuro = widget.buscar(_busca.text.trim(), _pagina);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
            floatingActionButton: widget.novo == null 
            ? null
            : FloatingActionButton.extended(
              onPressed: () async {
                if (await widget.novo!()) _carregar();
              },
              icon: const Icon(Icons.add, size: 28),
              label: const Text('Cadastrar', style: TextStyle(fontSize: 16)),
            ),
      body: Column(
        children: [
          if (widget.rotuloBusca != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: TextField(
                controller: _busca,
                decoration: InputDecoration(
                  labelText: widget.rotuloBusca,
                  prefixIcon: const Icon(Icons.search),
                ),
                onSubmitted: (_) => _carregar(0),
              ),
            ),
          if (widget.filtro != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: widget.filtro!(() => _carregar(0)),
            ),
          Expanded(
            child: FutureBuilder<Pagina<T>>(
              future: _futuro,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: TextButton(
                      onPressed: _carregar,
                      child: Text(
                        '${mensagemErro(snapshot.error!)} Tentar novamente',
                      ),
                    ),
                  );
                }
                final pagina = snapshot.data!;
                return ListView(
                  // espaço no fim para o botão flutuante não cobrir nada
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
                  children: [
                    if (pagina.itens.isEmpty)
                      const Center(child: Text('Nenhum registro encontrado.')),
                    for (final i in pagina.itens) widget.item(i, _carregar),
                    if (pagina.totalPaginas > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: pagina.numero > 0
                                ? () => _carregar(pagina.numero - 1)
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(
                            'Página ${pagina.numero + 1} de ${pagina.totalPaginas}',
                          ),
                          IconButton(
                            onPressed: pagina.numero + 1 < pagina.totalPaginas
                                ? () => _carregar(pagina.numero + 1)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
