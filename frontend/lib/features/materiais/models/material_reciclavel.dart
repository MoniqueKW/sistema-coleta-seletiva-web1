class MaterialReciclavel {
  final int id;
  final String nome;
  final String? descricao;
  final String unidade;
  final String? orientacao;
  final String situacao;

  MaterialReciclavel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      nome = json['nome'],
      descricao = json['descricao'],
      unidade = json['unidade'],
      orientacao = json['orientacao'],
      situacao = json['situacao'];

  bool get ativo => situacao == 'ATIVO';
}
