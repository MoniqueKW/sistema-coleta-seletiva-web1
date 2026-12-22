import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/features/materiais/models/material_reciclavel.dart';

class MaterialService {
  final _dio = ApiClient.dio;

  Future<Pagina<MaterialReciclavel>> listar(String nome, int pagina,
      {bool soAtivos = false, int tamanho = 20}) async {
    final r = await _dio.get(
      '/materiais',
      queryParameters: {
        'page': pagina,
        'size': tamanho,
        if (soAtivos) 'situacao': 'ATIVO',
        if (nome.isNotEmpty) 'nome': nome,
      },
    );
    return Pagina.fromJson(r.data, MaterialReciclavel.fromJson);
  }

  Future<void> salvar(Map<String, String?> dados, {int? id}) => id == null
      ? _dio.post('/materiais', data: dados)
      : _dio.put('/materiais/$id', data: dados);

  Future<void> excluir(int id) => _dio.delete('/materiais/$id');

  Future<void> alterarSituacao(int id, String situacao) =>
      _dio.patch('/materiais/$id/situacao', data: {'situacao': situacao});
}
