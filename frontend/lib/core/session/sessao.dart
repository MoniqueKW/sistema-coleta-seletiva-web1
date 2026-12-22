import 'package:material_ui/material_ui.dart';

enum Perfil { morador, operador, admin }

/// Usuário fictício escolhido na entrada. Na autenticação, o login preenche isto.
class Sessao {
  final Perfil perfil;
  final String nome;
  final int? id; // idMorador ou idOperador
  final int? idPonto; // só operador

  const Sessao(this.perfil, this.nome, {this.id, this.idPonto});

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
