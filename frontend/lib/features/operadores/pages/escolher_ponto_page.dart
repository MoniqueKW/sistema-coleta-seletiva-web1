import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/operadores/pages/operadores_page.dart';
import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';
import 'package:coleta_seletiva_front/features/pontos/services/ponto_coleta_service.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';

class EscolherPontoPage extends StatelessWidget {
  const EscolherPontoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<PontoColeta>(
      titulo: 'Escolha o ponto',
      rotuloBusca: 'Nome do ponto',
      buscar: (nome, pagina) async {
        final p = await PontoColetaService()
            .listar(nome: nome, pagina: pagina, situacao: 'ATIVO');
        return Pagina(p.conteudo, p.paginaAtual, p.totalPaginas);
      },
      item: (p, _) => Card(
        child: ListTile(
          title: Text(p.nome),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  OperadoresPage(idPonto: p.idPonto, selecionar: true),
            ),
          ),
        ),
      ),
    );
  }
}
