import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/features/home/pages/home_page.dart';
import 'package:coleta_seletiva_front/features/moradores/pages/moradores_page.dart';
import 'package:coleta_seletiva_front/features/operadores/pages/escolher_ponto_page.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    void abrir(Widget p) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => p));
    Widget opcao(String titulo, IconData icone, VoidCallback onTap) => Card(
      child: ListTile(leading: Icon(icone), title: Text(titulo), onTap: onTap),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Coleta Seletiva')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Entrar como (demonstração, sem senha)'),
          const SizedBox(height: 12),
          opcao('Morador', Icons.person_outline,
              () => abrir(const MoradoresPage(selecionar: true))),
          opcao('Operador', Icons.local_shipping_outlined,
              () => abrir(const EscolherPontoPage())),
          opcao(
            'Administrador',
            Icons.admin_panel_settings_outlined,
            () => Sessao.entrar(
              context,
              const Sessao(Perfil.admin, 'Administrador'),
              const HomePage(),
            ),
          ),
        ],
      ),
    );
  }
}
