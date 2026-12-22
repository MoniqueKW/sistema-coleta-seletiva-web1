class Morador {
  final int id;
  final String nome;
  final String email;
  final String? telefone;

  Morador.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      nome = json['nome'],
      email = json['email'],
      telefone = json['telefone'];
}
