import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/widgets/lista_paginada.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/pages/detalhe_solicitacao_page.dart';
import 'package:coleta_seletiva_front/features/pontos/services/ponto_coleta_service.dart';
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

  /// Visão do administrador: todas as solicitações.
  const MinhasSolicitacoesPage.todas({super.key})
      : idMorador = null,
        idPonto = null,
        idOperador = null;

  @override
  State<MinhasSolicitacoesPage> createState() => _MinhasSolicitacoesPageState();
}

class _MinhasSolicitacoesPageState extends State<MinhasSolicitacoesPage> {
  String? _situacao;
  int? _pontoEscolhido;
  DateTimeRange? _periodo;
  late final _pontos = PontoColetaService().listar(tamanho: 100);

  String _data(DateTime d) =>
      formatarDataHora(d.toIso8601String()).split(' ').first;

  Future<void> _escolherPeriodo(VoidCallback recarregar) async {
    final periodo = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _periodo,
    );
    if (periodo == null || !mounted) return;
    _periodo = periodo;
    recarregar();
  }

  Widget _filtros(VoidCallback recarregar) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String?>(
            initialValue: _situacao,
            decoration: const InputDecoration(labelText: 'Situação'),
            items: [
              const DropdownMenuItem<String?>(
                  value: null, child: Text('Todas')),
              for (final s in rotulosSituacao.entries)
                DropdownMenuItem<String?>(value: s.key, child: Text(s.value)),
            ],
            onChanged: (v) {
              _situacao = v;
              recarregar();
            },
          ),
          // o operador já está preso ao ponto dele
          if (widget.idPonto == null) ...[
            const SizedBox(height: 12),
            FutureBuilder(
              future: _pontos,
              builder: (context, snapshot) => DropdownButtonFormField<int?>(
                initialValue: _pontoEscolhido,
                isExpanded: true,
                decoration:
                    const InputDecoration(labelText: 'Ponto de coleta'),
                items: [
                  const DropdownMenuItem<int?>(
                      value: null, child: Text('Todos')),
                  for (final p in snapshot.data?.conteudo ?? [])
                    DropdownMenuItem<int?>(
                        value: p.idPonto, child: Text(p.nome)),
                ],
                onChanged: (v) {
                  _pontoEscolhido = v;
                  recarregar();
                },
              ),
            ),
          ],
          Wrap(
            children: [
              TextButton.icon(
                onPressed: () => _escolherPeriodo(recarregar),
                icon: const Icon(Icons.date_range),
                label: Text(_periodo == null
                    ? 'Todo o período'
                    : '${_data(_periodo!.start)} a ${_data(_periodo!.end)}'),
              ),
              if (_periodo != null)
                TextButton(
                  onPressed: () {
                    _periodo = null;
                    recarregar();
                  },
                  child: const Text('Limpar período'),
                ),
            ],
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ListaPaginada<Solicitacao>(
      titulo: widget.idMorador != null
          ? 'Minhas solicitações'
          : widget.idPonto != null
              ? 'Solicitações do ponto'
              : 'Solicitações',
      filtro: _filtros,
      buscar: (_, pagina) => SolicitacaoService().listar(
        idMorador: widget.idMorador,
        idPonto: widget.idPonto ?? _pontoEscolhido,
        situacao: _situacao,
        inicio: _periodo?.start,
        fim: _periodo?.end,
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
