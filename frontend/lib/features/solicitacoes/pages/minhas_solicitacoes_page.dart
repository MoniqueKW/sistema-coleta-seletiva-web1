import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/pages/detalhe_solicitacao_page.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/services/solicitacao_service.dart';

class MinhasSolicitacoesPage extends StatefulWidget {
  final int idMorador;

  const MinhasSolicitacoesPage({super.key, required this.idMorador});

  @override
  State<MinhasSolicitacoesPage> createState() => _MinhasSolicitacoesPageState();
}

class _MinhasSolicitacoesPageState extends State<MinhasSolicitacoesPage> {
  String? _situacao;

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<Solicitacao>(
      titulo: 'Minhas solicitações',
      filtro: (recarregar) => DropdownButtonFormField<String?>(
        initialValue: _situacao,
        decoration: const InputDecoration(labelText: 'Situação'),
        items: [
          const DropdownMenuItem<String?>(value: null, child: Text('Todas')),
          for (final s in rotulosSituacao.entries)
            DropdownMenuItem<String?>(value: s.key, child: Text(s.value)),
        ],
        onChanged: (v) {
          _situacao = v;
          recarregar();
        },
      ),
      buscar: (_, pagina) => SolicitacaoService().listar(
        idMorador: widget.idMorador,
        situacao: _situacao,
        pagina: pagina,
      ),
      item: (s, recarregar) => Card(
        child: ListTile(
          title: Text('${s.protocolo} - ${s.rotulo}'),
          subtitle: Text('Criada em ${formatarDataHora(s.dataCriacao)}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetalheSolicitacaoPage(id: s.id),
              ),
            );
            // a situação pode ter mudado no detalhe
            recarregar();
          },
        ),
      ),
    );
  }
}
