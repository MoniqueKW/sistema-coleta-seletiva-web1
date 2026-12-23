import 'package:coleta_seletiva_front/core/network/api_client.dart';

typedef Resumo = ({List porSituacao, List recolhidos});

class ResumoService {
  /// Sem período, o backend considera tudo.
  Future<Resumo> buscar({DateTime? inicio, DateTime? fim}) async {
    final parametros = <String, dynamic>{
      if (inicio != null && fim != null) ...{
        'dataInicio': inicio.toUtc().toIso8601String(),
        // inclui o último dia inteiro
        'dataFim': DateTime(fim.year, fim.month, fim.day, 23, 59, 59)
            .toUtc()
            .toIso8601String(),
      },
    };
    final respostas = await Future.wait([
      ApiClient.dio.get('/resumo/solicitacoes-por-situacao',
          queryParameters: parametros),
      ApiClient.dio.get('/resumo/quantidades-recolhidas',
          queryParameters: parametros),
    ]);
    return (
      porSituacao: respostas[0].data as List,
      recolhidos: respostas[1].data as List,
    );
  }
}
