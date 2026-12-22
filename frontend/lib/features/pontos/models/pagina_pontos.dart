import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';

class PaginaPontos {
  final List<PontoColeta> conteudo;
  final int paginaAtual;
  final int totalPaginas;
  final int totalElementos;
  final bool primeira;
  final bool ultima;

  PaginaPontos({
    required this.conteudo,
    required this.paginaAtual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.primeira,
    required this.ultima,
  });

  factory PaginaPontos.fromJson(Map<String, dynamic> json) {
    return PaginaPontos(
      conteudo: (json['content'] as List)
          .map(
            (item) =>
                PontoColeta.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      paginaAtual: json['number'] ?? 0,
      totalPaginas: json['totalPages'] ?? 0,
      totalElementos: json['totalElements'] ?? 0,
      primeira: json['first'] ?? true,
      ultima: json['last'] ?? true,
    );
  }
}
