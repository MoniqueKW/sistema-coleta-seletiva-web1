import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/moradores/models/endereco.dart';
import 'package:coleta_seletiva_front/features/moradores/services/morador_service.dart';

class EnderecosPage extends StatelessWidget {
  final int idMorador;
  final String nomeMorador;

  const EnderecosPage({
    super.key,
    required this.idMorador,
    required this.nomeMorador,
  });

  Future<bool> _editar(BuildContext context, [Endereco? e]) {
    return abrirFormulario(
      context,
      titulo: e == null ? 'Novo endereço' : 'Editar endereço',
      campos: [
        Campo('logradouro', 'Logradouro', 150, inicial: e?.logradouro),
        Campo('numero', 'Número (ou S/N)', 20, inicial: e?.numero),
        Campo('complemento', 'Complemento', 255,
            inicial: e?.complemento, obrigatorio: false),
        Campo('bairro', 'Bairro', 100, inicial: e?.bairro),
        Campo('municipio', 'Município', 100, inicial: e?.municipio),
        Campo('uf', 'UF', 2, inicial: e?.uf),
        Campo('cep', 'CEP', 10, inicial: e?.cep),
      ],
      salvar: (dados) =>
          MoradorService().salvarEndereco(idMorador, dados, id: e?.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<Endereco>(
      titulo: 'Endereços de $nomeMorador',
      buscar: (_, pagina) => MoradorService().enderecos(idMorador, pagina),
      novo: () => _editar(context),
      item: (e, recarregar) => Card(
        child: ListTile(
          title: Text('${e.logradouro}, ${e.numero}'),
          subtitle: Text(
            '${e.bairro} - ${e.municipio}/${e.uf}\nCEP: ${formatarCep(e.cep)}',
          ),
          trailing: IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () async {
            if (await _editar(context, e)) recarregar();
          }),
        ),
      ),
    );
  }
}
