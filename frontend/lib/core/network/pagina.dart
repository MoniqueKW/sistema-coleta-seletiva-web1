import 'package:dio/dio.dart';

class Pagina<T> {
  final List<T> itens;
  final int numero;
  final int totalPaginas;

  Pagina(this.itens, this.numero, this.totalPaginas);

  factory Pagina.fromJson(dynamic json, T Function(Map<String, dynamic>) ler) {
    return Pagina(
      (json['content'] as List)
          .map((e) => ler(Map<String, dynamic>.from(e as Map)))
          .toList(),
      json['number'] ?? 0,
      json['totalPages'] ?? 0,
    );
  }
}

//Usa a mensagem do ApiErroResponse do backend, quando houver.
String mensagemErro(Object erro) {
  if (erro is DioException) {
    final dados = erro.response?.data;
    if (dados is Map && dados['mensagem'] != null) {
      final campos = dados['fieldErrors'];
      //mostra o motivo de cada campo, quando o back informar
      return campos is Map && campos.isNotEmpty
          ? campos.values.join('\n')
          : '${dados['mensagem']}';
    }
  }
  return 'Não foi possível falar com o servidor.';
}