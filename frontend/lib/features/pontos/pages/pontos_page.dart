import 'package:flutter/material.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/pontos/models/ponto_coleta.dart';
import 'package:coleta_seletiva_front/features/pontos/services/ponto_coleta_service.dart';

class PontosPage extends StatefulWidget {
  const PontosPage({super.key});

  @override
  State<PontosPage> createState() => _PontosPageState();
}

class _PontosPageState extends State<PontosPage> {
  final PontoColetaService _service = PontoColetaService();

  late Future<List<PontoColeta>> _pontosFuture;

  @override
  void initState() {
    super.initState();
    _pontosFuture = _service.listar(situacao: 'ATIVO');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pontos de coleta'),
      ),
      body: FutureBuilder<List<PontoColeta>>(
        future: _pontosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Não foi possível carregar os pontos de coleta.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _pontosFuture = _service.listar(
                            situacao: 'ATIVO',
                          );
                        });
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final pontos = snapshot.data ?? [];

          if (pontos.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum ponto de coleta encontrado.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: pontos.length,
            itemBuilder: (context, index) {
              final ponto = pontos[index];

              return Card(
                color: Colors.white,
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ponto.nome,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${ponto.logradouro}, ${ponto.numero}',
                      ),
                      Text(
                        '${ponto.bairro} - '
                        '${ponto.municipio}/${ponto.uf}',
                      ),
                      Text('CEP: ${ponto.cep}'),
                      if (ponto.horarios != null)
                        Text('Horários: ${ponto.horarios}'),
                      if (ponto.contato != null)
                        Text('Contato: ${ponto.contato}'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ponto.recolhimentoDomiciliar
                                ? 'Realiza recolhimento domiciliar'
                                : 'Não realiza recolhimento domiciliar',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
