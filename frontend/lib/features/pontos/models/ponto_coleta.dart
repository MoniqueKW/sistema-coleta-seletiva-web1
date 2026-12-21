class PontoColeta {
  final int idPonto;
  final String nome;
  final String logradouro;
  final String numero;
  final String? complemento;
  final String bairro;
  final String municipio;
  final String uf;
  final String cep;
  final String? contato;
  final String? horarios;
  final String situacao;
  final bool recolhimentoDomiciliar;

  PontoColeta({
    required this.idPonto,
    required this.nome,
    required this.logradouro,
    required this.numero,
    this.complemento,
    required this.bairro,
    required this.municipio,
    required this.uf,
    required this.cep,
    this.contato,
    this.horarios,
    required this.situacao,
    required this.recolhimentoDomiciliar,
  });

  factory PontoColeta.fromJson(Map<String, dynamic> json) {
    return PontoColeta(
      idPonto: json['idPonto'],
      nome: json['nome'],
      logradouro: json['logradouro'],
      numero: json['numero'],
      complemento: json['complemento'],
      bairro: json['bairro'],
      municipio: json['municipio'],
      uf: json['uf'],
      cep: json['cep'],
      contato: json['contato'],
      horarios: json['horarios'],
      situacao: json['situacao'],
      recolhimentoDomiciliar: json['recolhimentoDomiciliar'],
    );
  }
}
