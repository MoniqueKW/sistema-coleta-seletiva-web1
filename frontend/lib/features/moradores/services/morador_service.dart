import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/features/moradores/models/endereco.dart';
import 'package:coleta_seletiva_front/features/moradores/models/morador.dart';

class MoradorService {
  final _dio = ApiClient.dio;

  Future<Pagina<Morador>> listar(String nome, int pagina) async {
    final r = await _dio.get(
      '/moradores',
      queryParameters: {
        'page': pagina,
        'size': 20,
        if (nome.isNotEmpty) 'nome': nome,
      },
    );
    return Pagina.fromJson(r.data, Morador.fromJson);
  }

  Future<Morador> buscar(int id) async =>
      Morador.fromJson((await _dio.get('/moradores/$id')).data);

  Future<void> salvar(Map<String, String?> dados, {int? id}) => id == null
      ? _dio.post('/moradores', data: dados)
      : _dio.put('/moradores/$id', data: dados);

  Future<void> excluir(int id) => _dio.delete('/moradores/$id');

  Future<Pagina<Endereco>> enderecos(int idMorador, int pagina) async {
    final r = await _dio.get(
      '/enderecos',
      queryParameters: {'idMorador': idMorador, 'page': pagina, 'size': 20},
    );
    return Pagina.fromJson(r.data, Endereco.fromJson);
  }

  Future<void> salvarEndereco(
    int idMorador,
    Map<String, String?> dados, {
    int? id,
  }) {
    final corpo = <String, dynamic>{...dados, 'uf': dados['uf']?.toUpperCase()};
    // o dono só é enviado no cadastro; o backend não permite trocar depois
    return id == null
        ? _dio.post('/enderecos', data: {...corpo, 'idMorador': idMorador})
        : _dio.put('/enderecos/$id', data: corpo);
  }
}
