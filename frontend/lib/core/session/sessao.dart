import 'package:material_ui/material_ui.dart';

enum Perfil { morador, operador, admin }

/// Usuário logado. Fica só em memória: recarregar a página pede o login de novo.
class Sessao {
  final Perfil perfil;
  final String nome;
  final int? id; // idMorador ou idOperador
  final int? idPonto; // só operador

  final String token;

  const Sessao(
    this.perfil,
    this.nome, {
    required this.token,
    this.id,
    this.idPonto,
  });

  static Sessao? atual;
  static bool get admin => atual?.perfil == Perfil.admin;

  static void entrar(BuildContext context, Sessao? sessao, Widget destino) {
    atual = sessao;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destino),
      (_) => false,
    );
  }
}
