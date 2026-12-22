/// Exibe o telefone como +55 (XX) XXXXX-XXXX (fixo: +55 (XX) XXXX-XXXX).
String formatarTelefone(String telefone) {
  var d = telefone.replaceAll(RegExp(r'\D'), '');
  if (d.length == 10 || d.length == 11) d = '55$d';
  if (!d.startsWith('55') || d.length < 12 || d.length > 13) return telefone;
  final corte = d.length - 4;
  return '+55 (${d.substring(2, 4)}) ${d.substring(4, corte)}-${d.substring(corte)}';
}
