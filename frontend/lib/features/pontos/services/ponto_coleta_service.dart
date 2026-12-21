import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';
import 'package:dio/dio.dart';

class PontoColetaService {
  final Dio _dio;

  PontoColetaService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  Future<List<PontoColeta>> listar({
    String? nome,
    String? municipio,
    String? bairro,
    String? situacao,
    bool? recolhimentoDomiciliar,
    int? idMaterial,
    int pagina = 0,
    int tamanho = 20,
  }) async {
    final parametros = <String, dynamic>{
      'page': pagina,
      'size': tamanho,
    };

    if (nome != null && nome.trim().isNotEmpty) {
      parametros['nome'] = nome.trim();
    }

    if (municipio != null && municipio.trim().isNotEmpty) {
      parametros['municipio'] = municipio.trim();
    }

    if (bairro != null && bairro.trim().isNotEmpty) {
      parametros['bairro'] = bairro.trim();
    }

    if (situacao != null) {
      parametros['situacao'] = situacao;
    }

    if (recolhimentoDomiciliar != null) {
      parametros['recolhimentoDomiciliar'] =
          recolhimentoDomiciliar;
    }

    if (idMaterial != null) {
      parametros['idMaterial'] = idMaterial;
    }

    final response = await _dio.get(
      '/pontos',
      queryParameters: parametros,
    );

    final dados = response.data;
    if (dados is! Map<String, dynamic> ||
        dados['content'] is! List) {
      throw const FormatException(
        'Formato de resposta inválido ao consultar pontos.',
      );
    }
    final conteudo = dados['content'] as List;
    return conteudo.map((item) {
      return PontoColeta.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }
}
