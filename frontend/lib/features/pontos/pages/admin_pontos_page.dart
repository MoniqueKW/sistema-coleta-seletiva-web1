import 'package:coleta_seletiva_front/core/utils/telefone.dart';
import 'package:coleta_seletiva_front/features/pontos/pages/materiais_ponto_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/operadores/pages/operadores_page.dart';
import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';
import 'package:coleta_seletiva_front/features/pontos/services/ponto_coleta_service.dart';

class AdminPontosPage extends StatelessWidget {
  const AdminPontosPage({super.key});

  Future<bool> _editar(BuildContext context, [PontoColeta? p]) {
    return abrirFormulario(
      context,
      titulo: p == null ? 'Novo ponto' : 'Editar ponto',
      campos: [
        Campo('nome', 'Nome', 150, inicial: p?.nome),
        Campo('logradouro', 'Logradouro', 150, inicial: p?.logradouro),
        Campo('numero', 'Número (ou S/N)', 20, inicial: p?.numero),
        Campo('complemento', 'Complemento', 255,
            inicial: p?.complemento, obrigatorio: false),
        Campo('bairro', 'Bairro', 100, inicial: p?.bairro),
        Campo('municipio', 'Município', 100, inicial: p?.municipio),
        Campo('uf', 'UF', 2, inicial: p?.uf),
        Campo('cep', 'CEP', 10, inicial: p?.cep),
        Campo('contato', 'Telefone com DDD', 20,
            inicial: p?.contato == null ? null : formatarTelefone(p!.contato!), obrigatorio: false),
        Campo('horarios', 'Horários', 255,
            inicial: p?.horarios, obrigatorio: false),
        Campo('recolhimentoDomiciliar', 'Faz recolhimento domiciliar', 5,
            inicial: '${p?.recolhimentoDomiciliar ?? false}', simNao: true),
      ],
      salvar: (dados) {
        final corpo = {
          ...dados,
          'uf': dados['uf']?.toUpperCase(),
          'recolhimentoDomiciliar':
              dados['recolhimentoDomiciliar'] == 'true',
        };
        return p == null
            ? ApiClient.dio.post('/pontos', data: corpo)
            : ApiClient.dio.put('/pontos/${p.idPonto}', data: corpo);
      },
    );
  }

  Future<void> _alternar(
    BuildContext context,
    PontoColeta p,
    VoidCallback recarregar,
  ) async {
    try {
      await ApiClient.dio.patch(
        '/pontos/${p.idPonto}/situacao',
        data: {'situacao': p.situacao == 'ATIVO' ? 'INATIVO' : 'ATIVO'},
      );
      recarregar();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<PontoColeta>(
      titulo: 'Gerenciar pontos',
      rotuloBusca: 'Nome do ponto',
      buscar: (nome, pagina) async {
        final r = await PontoColetaService()
            .listar(nome: nome, pagina: pagina);
        return Pagina(r.conteudo, r.paginaAtual, r.totalPaginas);
      },
      novo: () => _editar(context),
      item: (p, recarregar) => Card(
        child: ListTile(
          title: Text(p.nome),
          // botões embaixo para o nome não ficar espremido no celular
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
            '${p.bairro} - ${p.municipio}/${p.uf}\n'
            '${p.situacao == 'ATIVO' ? 'Ativo' : 'Inativo'}',
          ),
              Row(
            children: [
              IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () async {
                if (await _editar(context, p)) recarregar();
              }),
              IconButton(
                tooltip: 'Materiais aceitos',
                icon: const Icon(Icons.recycling),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MateriaisPontoPage(
                      idPonto: p.idPonto,
                      nomePonto: p.nome,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Operadores',
                icon: const Icon(Icons.badge_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OperadoresPage(idPonto: p.idPonto),
                  ),
                ),
              ),
              Switch(
                value: p.situacao == 'ATIVO',
                onChanged: (_) => _alternar(context, p, recarregar),
              ),
            ],
          ),
            ],
          ),
        ),
      ),
    );
  }
}
