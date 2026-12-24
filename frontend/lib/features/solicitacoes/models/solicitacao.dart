const rotulosSituacao = {
  'SOLICITADA': 'Solicitada',
  'AGENDADA': 'Agendada',
  'EM_RECOLHIMENTO': 'Em recolhimento',
  'CONCLUIDA': 'Concluída',
  'RECUSADA': 'Recusada',
  'CANCELADA': 'Cancelada',
};

/// dd/mm/aaaa hh:mm no horário do aparelho.
String formatarDataHora(String? iso) {
  if (iso == null) return '-';
  final d = DateTime.parse(iso).toLocal();
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)}/${d.year} '
      '${dois(d.hour)}:${dois(d.minute)}';
}

class Solicitacao {
  final Map<String, dynamic> _json;

  Solicitacao.fromJson(this._json);

  int get id => _json['id'];
  int get idMorador => _json['idMorador'];
  int get versao => _json['versao'];
  int get idPonto => _json['idPonto'];
  String get protocolo => _json['protocoloUnico'];
  String get situacao => _json['situacao'];
  String get rotulo => rotulosSituacao[situacao] ?? situacao;
  String? get observacoes => _json['observacoes'];
  String? get dataCriacao => _json['dataCriacao'];
  String? get dataAgendamento => _json['dataAgendamento'];
  String? get dataConclusao => _json['dataConclusao'];
  List get itens => _json['itens'] as List;

  bool get podeCancelar =>
      situacao == 'SOLICITADA' || situacao == 'AGENDADA';

  String get endereco {
    final complemento = _json['copiaComplemento'];
    return '${_json['copiaLogradouro']}, ${_json['copiaNumero']}'
        '${complemento == null ? '' : ', $complemento'}\n'
        '${_json['copiaBairro']} - ${_json['copiaMunicipio']}/${_json['copiaUf']}';
  }
}
