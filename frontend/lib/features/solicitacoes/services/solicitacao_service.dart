import 'package:dio/dio.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';

/// Material aceito pelo ponto, já com a unidade do cadastro do material.
typedef MaterialDoPonto = ({
  int id,
  String nome,
  String unidade,
  String? orientacao,
  num? limite,
});

class SolicitacaoService {
  final Dio _dio = ApiClient.dio;

  /// Vínculos do ponto, apenas com materiais ativos (RN01).
  Future<List<MaterialDoPonto>> materiaisDoPonto(int idPonto) async {
    final respostas = await Future.wait([
      _dio.get('/pontos/$idPonto/materiais', queryParameters: {'size': 100}),
      _dio.get('/materiais',
          queryParameters: {'situacao': 'ATIVO', 'size': 100}),
    ]);
    final ativos = {
      for (final m in respostas[1].data['content'] as List) m['id']: m,
    };
    return [
      for (final v in respostas[0].data['content'] as List)
        if (ativos[v['idMaterial']] != null)
          (
            id: v['idMaterial'] as int,
            nome: v['nomeMaterial'] as String,
            unidade: ativos[v['idMaterial']]['unidade'] as String,
            orientacao: ativos[v['idMaterial']]['orientacao'] as String?,
            limite: v['limiteOpcional'] as num?,
          ),
    ];
  }

  /// Cria a solicitação e devolve o protocolo.
  Future<String> criar({
    required int idMorador,
    required int idPonto,
    required int idEndereco,
    String? observacoes,
    required Map<int, num> quantidades, // idMaterial -> quantidade estimada
  }) async {
    final resposta = await _dio.post('/solicitacoes', data: {
      'idMorador': idMorador,
      'idPonto': idPonto,
      'idEndereco': idEndereco,
      'observacoes': observacoes,
      'itens': [
        for (final q in quantidades.entries)
          {'idMaterial': q.key, 'qtdEstimada': q.value},
      ],
    });
    return resposta.data['protocoloUnico'] as String;
  }
}
