import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/pages/detalhe_solicitacao_page.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/services/solicitacao_service.dart';

class MinhasSolicitacoesPage extends StatefulWidget {
  final int? idMorador;
  final int? idPonto; // só na visão do operador
  final int? idOperador;

  const MinhasSolicitacoesPage({super.key, required int this.idMorador})
      : idPonto = null,
        idOperador = null;

  const MinhasSolicitacoesPage.doPonto({
    super.key,
    required int this.idPonto,
    required int this.idOperador,
  }) : idMorador = null;

  @override
  State<MinhasSolicitacoesPage> createState() => _MinhasSolicitacoesPageState();
}

class _MinhasSolicitacoesPageState extends State<MinhasSolicitacoesPage> {
  String? _situacao;

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<Solicitacao>(
      titulo: widget.idPonto == null
          ? 'Minhas solicitações'
          : 'Solicitações do ponto',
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
        idPonto: widget.idPonto,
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
                builder: (_) => DetalheSolicitacaoPage(
                  id: s.id,
                  idOperador: widget.idOperador,
                ),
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
