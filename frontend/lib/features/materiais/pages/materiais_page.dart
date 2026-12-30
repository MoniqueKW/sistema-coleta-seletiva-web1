import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/materiais/models/material_reciclavel.dart';
import 'package:coleta_seletiva_front/features/materiais/services/material_service.dart';

class MateriaisPage extends StatelessWidget {
  const MateriaisPage({super.key});

  Future<bool> _editar(BuildContext context, [MaterialReciclavel? m]) {
    return abrirFormulario(
      context,
      titulo: m == null ? 'Novo material' : 'Editar material',
      campos: [
        Campo('nome', 'Nome', 100, inicial: m?.nome),
        Campo('unidade', 'Unidade de medida', 20,
            inicial: m?.unidade,
            opcoes: const {'kg': 'Quilograma (kg)', 'un': 'Peça (un)', 'L': 'Litro (L)'}),
        Campo('descricao', 'Descrição', 255,
            inicial: m?.descricao, obrigatorio: false),
        Campo('orientacao', 'Orientação de preparo', 255,
            inicial: m?.orientacao, obrigatorio: false),
      ],
      salvar: (dados) => MaterialService().salvar(dados, id: m?.id),
    );
  }

  Future<void> _alternar(
    BuildContext context,
    MaterialReciclavel m,
    VoidCallback recarregar,
  ) async {
    try {
      await MaterialService()
          .alterarSituacao(m.id, m.ativo ? 'INATIVO' : 'ATIVO');
      recarregar();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
    }
  }

  Future<void> _excluir(
    BuildContext context,
    MaterialReciclavel m,
    VoidCallback recarregar,
  ) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Excluir material'),
        content: Text('Excluir ${m.nome}?'),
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
      await MaterialService().excluir(m.id);
      recarregar();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<MaterialReciclavel>(
      titulo: 'Materiais',
      rotuloBusca: 'Nome do material',
      buscar: (nome, pagina) => MaterialService()
          .listar(nome, pagina, soAtivos: !Sessao.admin),
      novo: Sessao.admin ? () => _editar(context) : null,
      item: (m, recarregar) => Card(
        child: ListTile(
          title: Text('${m.nome} (${m.unidade})'),
          subtitle: Text(
            [
              if (m.descricao != null) 'Descrição: ${m.descricao}',
              if (m.orientacao != null) 'Preparo: ${m.orientacao}',
              m.ativo ? 'Ativo' : 'Inativo',
            ].join('\n'),
          ),
          trailing: !Sessao.admin
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () async {
                      if (await _editar(context, m)) recarregar();
                    }),
                    IconButton(
                      tooltip: 'Excluir material',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _excluir(context, m, recarregar),
                    ),
                    Switch(
                      value: m.ativo,
                      onChanged: (_) => _alternar(context, m, recarregar),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
