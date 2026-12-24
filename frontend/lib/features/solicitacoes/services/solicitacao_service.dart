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

  /// Correção antes do agendamento (RN04). A versão evita sobrescrever
  /// uma alteração feita por outra pessoa (RN06).
  Future<void> editar(
    int id, {
    required int versao,
    required int idPonto,
    int? idEndereco, // null mantém o endereço atual
    required String observacoes,
    required Map<int, num> quantidades,
  }) =>
      _dio.patch('/solicitacoes/$id', data: {
        'versao': versao,
        'idPonto': idPonto,
        if (idEndereco != null) 'idEndereco': idEndereco,
        'observacoes': observacoes,
        'itens': [
          for (final q in quantidades.entries)
            {'idMaterial': q.key, 'qtdEstimada': q.value},
        ],
      });

  Future<Pagina<Solicitacao>> listar({
    int? idMorador,
    int? idPonto,
    String? situacao,
    DateTime? inicio,
    DateTime? fim,
    int pagina = 0,
  }) async {
    final r = await _dio.get('/solicitacoes', queryParameters: {
      if (idMorador != null) 'idMorador': idMorador,
      if (idPonto != null) 'idPonto': idPonto,
      if (situacao != null) 'situacao': situacao,
      // o backend só filtra o período com as duas datas
      if (inicio != null && fim != null) ...{
        'dataInicio': inicio.toUtc().toIso8601String(),
        // inclui o último dia inteiro
        'dataFim': DateTime(fim.year, fim.month, fim.day, 23, 59, 59)
            .toUtc()
            .toIso8601String(),
      },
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

  Future<void> cancelar(int id, String motivo, {int? idOperador}) =>
      _acao(id, 'cancelar', {
        'motivo': motivo,
        if (idOperador != null) 'idOperador': idOperador,
      });

  Future<void> agendar(int id, int idOperador, DateTime data) => _acao(
        id,
        'agendar',
        {'idOperador': idOperador},
        {'dataAgendamento': data.toUtc().toIso8601String()},
      );

  Future<void> recusar(int id, int idOperador, String motivo) =>
      _acao(id, 'recusar', {'idOperador': idOperador, 'motivo': motivo});

  Future<void> iniciar(int id, int idOperador) =>
      _acao(id, 'iniciar-recolhimento', {'idOperador': idOperador});

  Future<void> reagendar(
    int id,
    int idOperador,
    DateTime data,
    String motivo,
    String infoTentativa,
  ) =>
      _acao(
        id,
        'reagendar',
        {
          'idOperador': idOperador,
          'motivo': motivo,
          'infoTentativa': infoTentativa,
        },
        {'dataAgendamento': data.toUtc().toIso8601String()},
      );

  /// quantidades: idMaterial -> quantidade efetiva
  Future<void> concluir(
    int id,
    int idOperador,
    Map<int, num> quantidades,
  ) =>
      _acao(id, 'concluir', {'idOperador': idOperador}, {
        'itens': [
          for (final q in quantidades.entries)
            {'idMaterial': q.key, 'quantidadeEfetiva': q.value},
        ],
      });

  Future<void> _acao(
    int id,
    String acao,
    Map<String, dynamic> parametros, [
    Object? corpo,
  ]) =>
      _dio.patch(
        '/solicitacoes/$id/$acao',
        queryParameters: parametros,
        data: corpo,
      );
}
