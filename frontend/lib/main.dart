
import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/perfil/pages/perfil_page.dart';

void main() {
  runApp(const ColetaSeletivaApp());
}

class ColetaSeletivaApp extends StatelessWidget {
  const ColetaSeletivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coleta Seletiva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const PerfilPage(),
    );
  }
}
