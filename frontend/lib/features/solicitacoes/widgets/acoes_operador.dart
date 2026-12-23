import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/services/solicitacao_service.dart';

/// Botões do operador, conforme a situação da solicitação (RF10 a RF14).
class AcoesOperador extends StatelessWidget {
  final Solicitacao solicitacao;
  final int idOperador;
  final VoidCallback aoMudar;

  const AcoesOperador({
    super.key,
    required this.solicitacao,
    required this.idOperador,
    required this.aoMudar,
  });

  SolicitacaoService get _service => SolicitacaoService();

  Future<DateTime?> _escolherDataHora(BuildContext context) async {
    final agora = DateTime.now();
    final data = await showDatePicker(
      context: context,
      initialDate: agora.add(const Duration(days: 1)),
      firstDate: agora,
      lastDate: agora.add(const Duration(days: 365)),
    );
    if (data == null || !context.mounted) return null;
    final hora = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (hora == null) return null;
    return DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
  }

  /// Executa uma ação sem formulário e mostra o erro do backend, se houver.
  Future<void> _executar(
    BuildContext context,
    Future<void> Function() acao,
  ) async {
    try {
      await acao();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
      }
    }
    aoMudar(); // mesmo com erro, a situação pode ter mudado
  }

  Future<void> _agendar(BuildContext context) async {
    final data = await _escolherDataHora(context);
    if (data == null || !context.mounted) return;
    await _executar(
      context,
      () => _service.agendar(solicitacao.id, idOperador, data),
    );
  }

  Future<void> _recusar(BuildContext context) async {
    final salvou = await abrirFormulario(
      context,
      titulo: 'Recusar solicitação',
      campos: const [Campo('motivo', 'Motivo', 255)],
      salvar: (d) =>
          _service.recusar(solicitacao.id, idOperador, d['motivo']!),
    );
    if (salvou) aoMudar();
  }

  Future<void> _reagendar(BuildContext context) async {
    final data = await _escolherDataHora(context);
    if (data == null || !context.mounted) return;
    final salvou = await abrirFormulario(
      context,
      titulo: 'Novo horário: '
          '${formatarDataHora(data.toIso8601String())}',
      campos: const [
        Campo('motivo', 'Justificativa', 255),
        Campo('infoTentativa', 'O que aconteceu', 255),
      ],
      salvar: (d) => _service.reagendar(
        solicitacao.id,
        idOperador,
        data,
        d['motivo']!,
        d['infoTentativa']!,
      ),
    );
    if (salvou) aoMudar();
  }

  String? _validarQuantidade(String unidade, String texto) {
    final valor = num.tryParse(texto.replaceAll(',', '.'));
    if (valor == null || valor < 0) return 'Informe zero ou mais';
    const pecas = [
      'un', 'und', 'unid', 'unidade', 'unidades', 'pç', 'peça', 'peças',
    ];
    if (pecas.contains(unidade.toLowerCase()) && valor % 1 != 0) {
      return 'Informe um número inteiro';
    }
    return null;
  }

  Future<void> _concluir(BuildContext context) async {
    final salvou = await abrirFormulario(
      context,
      titulo: 'Quantidades recolhidas',
      campos: [
        for (final i in solicitacao.itens)
          Campo(
            '${i['idMaterial']}',
            '${i['nomeMaterial']} (${i['copiaUnidade']})',
            12,
            validar: (t) => _validarQuantidade(i['copiaUnidade'], t),
          ),
      ],
      salvar: (d) => _service.concluir(solicitacao.id, idOperador, {
        for (final e in d.entries)
          int.parse(e.key): num.parse(e.value!.replaceAll(',', '.')),
      }),
    );
    if (salvou) aoMudar();
  }

  @override
  Widget build(BuildContext context) {
    Widget botao(String texto, Future<void> Function(BuildContext) acao) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ElevatedButton(
            onPressed: () => acao(context),
            child: Text(texto),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (solicitacao.situacao) {
        'SOLICITADA' => [
            botao('Agendar', _agendar),
            botao('Recusar', _recusar),
          ],
        'AGENDADA' => [
            botao(
              'Iniciar recolhimento',
              (c) => _executar(
                  c, () => _service.iniciar(solicitacao.id, idOperador)),
            ),
            botao('Reagendar', _reagendar),
          ],
        'EM_RECOLHIMENTO' => [
            botao('Concluir', _concluir),
            botao('Registrar tentativa sem sucesso', _reagendar),
          ],
        _ => [],
      },
    );
  }
}
