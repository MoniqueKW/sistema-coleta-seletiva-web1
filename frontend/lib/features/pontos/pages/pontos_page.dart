
import 'package:flutter/material.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';

class PontosPage extends StatelessWidget {
  const PontosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pontos de coleta'),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 64,
                color: AppTheme.primaryColor,
              ),
              SizedBox(height: 16),
              Text(
                'Consulta de pontos de coleta',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGreen,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Aqui serão apresentados os pontos disponíveis '
                'e os materiais aceitos por cada um.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
