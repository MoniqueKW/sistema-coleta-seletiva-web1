import 'package:dio/dio.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8080';

  static final Dio dio = _criar();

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
      ),
    );
}
