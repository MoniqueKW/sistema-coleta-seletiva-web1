import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/features/resumo/pages/resumo_page.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/pages/criar_solicitacao_page.dart';
import 'package:coleta_seletiva_front/features/solicitacoes/pages/minhas_solicitacoes_page.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/features/moradores/pages/enderecos_page.dart';
import 'package:coleta_seletiva_front/features/moradores/services/morador_service.dart';
import 'package:coleta_seletiva_front/features/auth/pages/login_page.dart';
import 'package:coleta_seletiva_front/features/pontos/pages/admin_pontos_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/theme/app_theme.dart';
import 'package:coleta_seletiva_front/features/home/widgets/home_card.dart';
import 'package:coleta_seletiva_front/features/materiais/pages/materiais_page.dart';
import 'package:coleta_seletiva_front/features/moradores/pages/moradores_page.dart';
import 'package:coleta_seletiva_front/features/pontos/pages/pontos_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  List<Widget> _cards(BuildContext context) {
    final sessao = Sessao.atual!;
    void abrir(Widget p) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => p));
    Widget card(String t, String d, IconData i, VoidCallback f) =>
        HomeCard(title: t, description: d, icon: i, onTap: f);
    final materiais = card('Materiais', 'Materiais e como preparar.',
        Icons.recycling, () => abrir(const MateriaisPage()));
    final pontos = card('Pontos de coleta', 'Encontre onde descartar.',
        Icons.location_on_outlined, () => abrir(const PontosPage()));

    return switch (sessao.perfil) {
      Perfil.morador => [
        pontos,
        materiais,
        card('Solicitar recolhimento', 'Peça a coleta no seu endereço.',
            Icons.local_shipping_outlined, () {
          abrir(CriarSolicitacaoPage(
              idMorador: sessao.id!, nomeMorador: sessao.nome));
        }),
        card('Minhas solicitações', 'Acompanhe e cancele.',
            Icons.receipt_long_outlined, () {
          abrir(MinhasSolicitacoesPage(idMorador: sessao.id!));
        }),
        card('Meus endereços', 'Cadastre e edite.', Icons.home_outlined, () {
          abrir(EnderecosPage(idMorador: sessao.id!, nomeMorador: sessao.nome));
        }),
        card('Meus dados', 'Atualize seu cadastro.', Icons.person_outline,
            () async {
          try {
            final m = await MoradorService().buscar(sessao.id!);
            if (!context.mounted || !await editarMorador(context, m)) return;
            final novo = await MoradorService().buscar(sessao.id!);
            if (!context.mounted) return;
            // recria a home para mostrar o nome atualizado
            Sessao.entrar(
              context,
              Sessao(
                Perfil.morador,
                novo.nome,
                token: sessao.token,
                id: novo.id,
              ),
              const HomePage(),
            );
          } catch (e) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(mensagemErro(e))));
          }
        }),
      ],
      Perfil.operador => [
        card('Solicitações do ponto', 'Agende e execute coletas.',
            Icons.assignment_outlined, () {
          abrir(MinhasSolicitacoesPage.doPonto(
              idPonto: sessao.idPonto!, idOperador: sessao.id!));
        }),
        pontos,
        materiais,
      ],
      Perfil.admin => [
        card('Pontos de coleta', 'Pontos e operadores.',
            Icons.location_on_outlined, () => abrir(const AdminPontosPage())),
        materiais,
        card('Solicitações', 'Consulte os registros.',
            Icons.assignment_outlined,
            () => abrir(const MinhasSolicitacoesPage.todas())),
        card('Moradores', 'Consulte os cadastros.', Icons.people_outline,
            () => abrir(const MoradoresPage())),
        card('Resumo gerencial', 'Totais de coleta.',
            Icons.bar_chart, () => abrir(const ResumoPage())),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => Sessao.entrar(context, null, const LoginPage()),
          ),
        ],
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Olá, ${Sessao.atual!.nome}!',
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
                  childAspectRatio: isWide ? 1.3 : 1.8,
                  children: _cards(context),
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
