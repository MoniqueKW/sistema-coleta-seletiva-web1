import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/home/pages/home_page.dart';

typedef Operador = ({int id, String nome, String email});

class OperadoresPage extends StatelessWidget {
  final int idPonto;
  final bool selecionar;

  const OperadoresPage({
    super.key,
    required this.idPonto,
    this.selecionar = false,
  });

  String get _url => '/pontos/$idPonto/operadores';

  Future<Pagina<Operador>> _listar(String nome, int pagina) async {
    final r = await ApiClient.dio.get(
      _url,
      queryParameters: {
        'page': pagina,
        if (nome.isNotEmpty) 'nome': nome,
      },
    );
    return Pagina.fromJson(
      r.data,
      (j) => (id: j['id'], nome: j['nome'], email: j['email']),
    );
  }

  Future<bool> _editar(BuildContext context, [Operador? o]) {
    return abrirFormulario(
      context,
      titulo: o == null ? 'Novo operador' : 'Editar operador',
      campos: [
        Campo('nome', 'Nome', 150, inicial: o?.nome),
        Campo('email', 'E-mail', 255, inicial: o?.email),
      ],
      salvar: (dados) => o == null
          ? ApiClient.dio.post(_url, data: dados)
          : ApiClient.dio.put('$_url/${o.id}', data: dados),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<Operador>(
      titulo: selecionar ? 'Quem é você?' : 'Operadores do ponto',
      rotuloBusca: 'Nome do operador',
      buscar: _listar,
      novo: selecionar ? null : () => _editar(context),
      item: (o, recarregar) => Card(
        child: ListTile(
          title: Text(o.nome),
          subtitle: Text(o.email),
          onTap: !selecionar
              ? null
              : () => Sessao.entrar(
                  context,
                  Sessao(Perfil.operador, o.nome, id: o.id, idPonto: idPonto),
                  const HomePage(),
                ),
          trailing: selecionar
              ? null
              : IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () async {
                  if (await _editar(context, o)) recarregar();
                }),
        ),
      ),
    );
  }
}
