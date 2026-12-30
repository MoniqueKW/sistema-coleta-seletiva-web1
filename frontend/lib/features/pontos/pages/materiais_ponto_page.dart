import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/materiais/models/material_reciclavel.dart';
import 'package:coleta_seletiva_front/features/materiais/services/material_service.dart';

typedef Vinculo = ({
  int idMaterial,
  String nome,
  String? observacoes,
  num? limite,
});

class MateriaisPontoPage extends StatelessWidget {
  final int idPonto;
  final String nomePonto;

  const MateriaisPontoPage({
    super.key,
    required this.idPonto,
    required this.nomePonto,
  });

  String get _url => '/pontos/$idPonto/materiais';

  Future<List<MaterialReciclavel>> _ativos() async => (await MaterialService()
          .listar('', 0, soAtivos: true, tamanho: 100))
      .itens;

  Future<Pagina<Vinculo>> _listar(String _, int pagina) async {
    final r = await ApiClient.dio.get(
      _url,
      queryParameters: {'page': pagina, 'size': 20},
    );
    return Pagina.fromJson(
      r.data,
      (j) => (
        idMaterial: j['idMaterial'],
        nome: j['nomeMaterial'],
        observacoes: j['observacoes'],
        limite: j['limiteOpcional'],
      ),
    );
  }

  void _avisar(BuildContext context, String texto) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<bool> _editar(BuildContext context, [Vinculo? v]) async {
    var materiais = <MaterialReciclavel>[];
    if (v == null) {
      try {
        materiais = await _ativos();
      } catch (e) {
        if (context.mounted) _avisar(context, mensagemErro(e));
        return false;
      }
      if (!context.mounted) return false;
    }
    return abrirFormulario(
      context,
      titulo: v == null ? 'Vincular material' : v.nome,
      campos: [
        if (v == null)
          Campo('idMaterial', 'Material', 10, opcoes: {
            for (final m in materiais) '${m.id}': '${m.nome} (${m.unidade})',
          }),
        Campo('observacoes', 'Observações', 255,
            inicial: v?.observacoes, obrigatorio: false),
        Campo('limiteOpcional', 'Limite por solicitação', 12,
            inicial: v?.limite?.toString(), obrigatorio: false),
      ],
      salvar: (dados) {
        final corpo = {
          ...dados,
          'limiteOpcional': dados['limiteOpcional']?.replaceAll(',', '.'),
        };
        return v == null
            ? ApiClient.dio.post(_url, data: corpo)
            : ApiClient.dio.put('$_url/${v.idMaterial}', data: corpo);
      },
    );
  }

  Future<void> _remover(
    BuildContext context,
    Vinculo v,
    VoidCallback recarregar,
  ) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text('Remover ${v.nome} deste ponto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await ApiClient.dio.delete('$_url/${v.idMaterial}');
      recarregar();
    } catch (e) {
      if (context.mounted) _avisar(context, mensagemErro(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = Sessao.admin;
    // orientações de preparo (RF06) vêm do cadastro do material
    final detalhes = _ativos().then((l) => {for (final m in l) m.id: m});
    return ListaPaginada<Vinculo>(
      titulo: 'Materiais de $nomePonto',
      buscar: _listar,
      novo: admin ? () => _editar(context) : null,
      item: (v, recarregar) => Card(
        child: FutureBuilder<Map<int, MaterialReciclavel>>(
          future: detalhes,
          builder: (context, snapshot) {
            final m = snapshot.data?[v.idMaterial];
            return ListTile(
              title: Text(v.nome),
              subtitle: Text(
                [
                  if (m?.orientacao != null) 'Preparo: ${m!.orientacao}',
                  if (v.observacoes != null)
                    'Observações do ponto: ${v.observacoes}',
                  if (v.limite != null)
                    'Limite: ${v.limite} ${m?.unidade ?? ''}',
                ].join('\n'),
              ),
              trailing: !admin
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () async {
                          if (await _editar(context, v)) recarregar();
                        }),
                        IconButton(
                          tooltip: 'Remover',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _remover(context, v, recarregar),
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
