import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/api_client.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/auth/pages/login_page.dart';

final _navegador = GlobalKey<NavigatorState>();
final _avisos = GlobalKey<ScaffoldMessengerState>();

void main() {
  ApiClient.aoExpirarSessao = () {
    final context = _navegador.currentContext;
    if (context == null) return;
    // fecha telas e janelas abertas e volta para o login
    Sessao.entrar(context, null, const LoginPage());
    _avisos.currentState?.showSnackBar(
      const SnackBar(content: Text('Sua sessão expirou. Entre novamente.')),
    );
  };
  runApp(const ColetaSeletivaApp());
}

class ColetaSeletivaApp extends StatelessWidget {
  const ColetaSeletivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coleta Seletiva',
      navigatorKey: _navegador,
      scaffoldMessengerKey: _avisos,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginPage(),
    );
  }
}
