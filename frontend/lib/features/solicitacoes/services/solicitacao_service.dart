import 'package:dio/dio.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/models/solicitacao.dart';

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

  Future<Pagina<Solicitacao>> listar({
    required int idMorador,
    String? situacao,
    int pagina = 0,
  }) async {
    final r = await _dio.get('/solicitacoes', queryParameters: {
      'idMorador': idMorador,
      if (situacao != null) 'situacao': situacao,
      'page': pagina,
      'size': 20,
      'sort': 'dataCriacao,desc',
    });
    return Pagina.fromJson(r.data, Solicitacao.fromJson);
  }

  Future<Solicitacao> buscar(int id) async => Solicitacao.fromJson(
      Map<String, dynamic>.from((await _dio.get('/solicitacoes/$id')).data));

  Future<String> nomeDoPonto(int idPonto) async =>
      (await _dio.get('/pontos/$idPonto')).data['nome'] as String;

  Future<List> historico(int idSolicitacao) async {
    final r = await _dio.get('/historicos', queryParameters: {
      'idSolicitacao': idSolicitacao,
      'size': 100,
    });
    return r.data['content'] as List;
  }

  Future<void> cancelar(int id, String motivo) => _dio.patch(
        '/solicitacoes/$id/cancelar',
        queryParameters: {'motivo': motivo},
      );
}
