import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/utils/telefone.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/moradores/models/morador.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/features/home/pages/home_page.dart';
import 'package:coleta_seletiva_front/features/moradores/services/morador_service.dart';

/// Usada no cadastro e em "Meus dados".
Future<bool> editarMorador(BuildContext context, [Morador? m]) {
  return abrirFormulario(
    context,
    titulo: m == null ? 'Novo morador' : 'Editar morador',
    campos: [
      Campo('nome', 'Nome', 150, inicial: m?.nome),
      Campo('email', 'E-mail', 255, inicial: m?.email),
      Campo('telefone', 'Telefone com DDD', 20,
          inicial: m?.telefone == null ? null : formatarTelefone(m!.telefone!), obrigatorio: false),
    ],
    salvar: (dados) => MoradorService().salvar(dados, id: m?.id),
  );
}

class MoradoresPage extends StatelessWidget {
  final bool selecionar; // true na entrada; false na consulta do admin

  const MoradoresPage({super.key, this.selecionar = false});

  Future<void> _excluir(
    BuildContext context,
    Morador m,
    VoidCallback recarregar,
  ) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir morador'),
        content: Text('Excluir ${m.nome} e seus endereços?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await MoradorService().excluir(m.id);
      recarregar();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<Morador>(
      titulo: selecionar ? 'Quem é você?' : 'Moradores',
      rotuloBusca: 'Nome do morador',
      buscar: MoradorService().listar,
      novo: selecionar ? () => editarMorador(context) : null,
      item: (m, recarregar) => Card(
        child: ListTile(
          title: Text(m.nome),
          subtitle: Text([
            m.email,
            if (m.telefone != null) formatarTelefone(m.telefone!),
          ].join('\n')),
          trailing: selecionar
              ? null
              : IconButton(
                  tooltip: 'Excluir morador',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _excluir(context, m, recarregar),
                ),
          onTap: !selecionar
              ? null
              : () => Sessao.entrar(
                  context,
                  Sessao(Perfil.morador, m.nome, id: m.id),
                  const HomePage(),
                ),
        ),
      ),
    );
  }
}
