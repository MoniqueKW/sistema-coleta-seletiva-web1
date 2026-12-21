import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/home/widgets/home_card.dart';
import 'package:coleta_seletiva_front/features/pontos/pages/pontos_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Coleta Seletiva',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bem-vindo ao Coleta Seletiva!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGreen,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Encontre pontos de coleta, consulte materiais '
                    'aceitos e acompanhe suas solicitações.',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'O que você deseja fazer?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGreen,
              ),
            ),

            const SizedBox(height: 20),

            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 700;

                return GridView.count(
                  crossAxisCount: isWide ? 3 : 1,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isWide ? 1.3 : 2.2,
                  children: [
                    HomeCard(
                      title: 'Pontos de coleta',
                      description:
                          'Encontre locais disponíveis para descarte.',
                      icon: Icons.location_on_outlined,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PontosPage(),
                          ),
                        );
                      },
                    ),
                    HomeCard(
                      title: 'Materiais',
                      description:
                          'Consulte os materiais aceitos para coleta.',
                      icon: Icons.recycling,
                      onTap: () {},
                    ),
                    HomeCard(
                      title: 'Solicitações',
                      description:
                          'Acompanhe suas solicitações de coleta.',
                      icon: Icons.assignment_outlined,
                      onTap: () {},
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 32),

            const Center(
              child: Text(
                'Sistema de Coleta Seletiva',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
