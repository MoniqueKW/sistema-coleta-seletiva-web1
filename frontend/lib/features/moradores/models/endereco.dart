class Endereco {
  final int id;
  final String logradouro;
  final String numero;
  final String? complemento;
  final String bairro;
  final String municipio;
  final String uf;
  final String cep;

  Endereco.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      logradouro = json['logradouro'],
      numero = json['numero'],
      complemento = json['complemento'],
      bairro = json['bairro'],
      municipio = json['municipio'],
      uf = json['uf'],
      cep = json['cep'];
}
