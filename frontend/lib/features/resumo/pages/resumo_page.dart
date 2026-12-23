import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/resumo/services/resumo_service.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';

class ResumoPage extends StatefulWidget {
  const ResumoPage({super.key});

  @override
  State<ResumoPage> createState() => _ResumoPageState();
}

class _ResumoPageState extends State<ResumoPage> {
  DateTimeRange? _periodo;
  late Future<Resumo> _futuro = _carregar();

  Future<Resumo> _carregar() => ResumoService()
      .buscar(inicio: _periodo?.start, fim: _periodo?.end);

  void _atualizar() => setState(() {
        _futuro = _carregar();
      });

  Future<void> _escolherPeriodo() async {
    final periodo = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _periodo,
    );
    if (periodo == null || !mounted) return;
    _periodo = periodo;
    _atualizar();
  }

  String _data(DateTime d) => formatarDataHora(d.toIso8601String())
      .split(' ')
      .first;

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Text(
          texto,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGreen,
          ),
        ),
      );

  Widget _linha(String nome, String valor) => Card(
        child: ListTile(
          title: Text(nome),
          trailing: Text(
            valor,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
      );

  List<Widget> _conteudo(AsyncSnapshot<Resumo> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const [
        SizedBox(height: 40),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (snapshot.hasError) {
      return [
        TextButton(
          onPressed: _atualizar,
          child: Text('${mensagemErro(snapshot.error!)} Tentar novamente'),
        ),
      ];
    }
    final r = snapshot.data!;
    return [
      _titulo('Solicitações por situação'),
      for (final s in r.porSituacao)
        _linha(
          rotulosSituacao[s['situacao']] ?? s['situacao'],
          '${s['total']}',
        ),
      _titulo('Quantidades recolhidas'),
      if (r.recolhidos.isEmpty)
        const Text('Nada recolhido neste período.'),
      for (final q in r.recolhidos)
        _linha(q['nomeMaterial'], '${q['totalRecolhido']} ${q['unidade']}'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo gerencial')),
      body: FutureBuilder<Resumo>(
        future: _futuro,
        builder: (context, snapshot) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _escolherPeriodo,
                      icon: const Icon(Icons.date_range),
                      label: Text(_periodo == null
                          ? 'Todo o período'
                          : '${_data(_periodo!.start)} a '
                              '${_data(_periodo!.end)}'),
                    ),
                    if (_periodo != null)
                      TextButton(
                        onPressed: () {
                          _periodo = null;
                          _atualizar();
                        },
                        child: const Text('Limpar período'),
                      ),
                    ..._conteudo(snapshot),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
