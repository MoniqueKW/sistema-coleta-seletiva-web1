import 'package:dio/dio.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8080';

  static final Dio dio = _criar();

  /// Chamado quando o back recusa o token da sessão atual (401). Definido no main.
  static void Function()? aoExpirarSessao;

  static Dio _criar() => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = Sessao.atual?.token;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (erro, handler) {
          final token = Sessao.atual?.token;
          // compara o token para ignorar resposta atrasada de uma sessão anterior
          if (erro.response?.statusCode == 401 &&
              token != null &&
              erro.requestOptions.headers['Authorization'] == 'Bearer $token') {
            Sessao.atual = null; // evita repetir o aviso
            aoExpirarSessao?.call();
          }
          handler.next(erro);
        },
      ),
    );
}
