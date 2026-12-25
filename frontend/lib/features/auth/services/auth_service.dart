import 'package:dio/dio.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';

class AuthService {
  final _dio = ApiClient.dio;

  Future<void> cadastrarMorador(Map<String, String?> dados) =>
      _dio.post('/auth/cadastro/morador', data: dados);

  Future<void> cadastrarOperador(int idPonto, Map<String, String?> dados) => _dio
      .post('/auth/cadastro/operador', data: {...dados, 'idPonto': idPonto});

  /// Autentica e devolve a sessão pronta, já com o nome do usuário.
  Future<Sessao> login(String email, String senha) async {
    Sessao.atual = null; // não envia token antigo
    final r = await _dio.post(
      '/auth/login',
      data: {'email': email, 'senha': senha},
    );
    final dados = r.data as Map;
    final token = dados['token'] as String;
    // o login não devolve o nome, então busca no cadastro
    final auth = Options(headers: {'Authorization': 'Bearer $token'});

    Future<String> nome(String url) async =>
        (await _dio.get(url, options: auth)).data['nome'] as String;

    switch (dados['perfil']) {
      case 'MORADOR':
        final id = dados['idMorador'] as int;
        return Sessao(
          Perfil.morador,
          await nome('/moradores/$id'),
          token: token,
          id: id,
        );
      case 'OPERADOR':
        final id = dados['idOperador'] as int;
        final idPonto = dados['idPonto'] as int;
        return Sessao(
          Perfil.operador,
          await nome('/pontos/$idPonto/operadores/$id'),
          token: token,
          id: id,
          idPonto: idPonto,
        );
      case 'ADMIN':
        return Sessao(Perfil.admin, 'Administrador', token: token);
      default:
        throw StateError('Perfil desconhecido: ${dados['perfil']}');
    }
  }
}
