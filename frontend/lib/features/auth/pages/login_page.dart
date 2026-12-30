import 'package:material_ui/material_ui.dart';
import 'package:coleta_seletiva_front/core/network/pagina.dart';
import 'package:coleta_seletiva_front/core/session/sessao.dart';
import 'package:coleta_seletiva_front/core/widgets/form_dialog.dart';
import 'package:coleta_seletiva_front/features/auth/services/auth_service.dart';
import 'package:coleta_seletiva_front/features/home/pages/home_page.dart';
import 'package:coleta_seletiva_front/features/pontos/pages/pontos_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _ocultar = true;
  bool _entrando = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_entrando || !_form.currentState!.validate()) return;
    setState(() {
      _entrando = true;
      _erro = null;
    });
    try {
      final sessao = await AuthService().login(_email.text.trim(), _senha.text);
      if (!mounted) return;
      Sessao.entrar(context, sessao, const HomePage());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _entrando = false;
        _erro = mensagemErro(e);
      });
    }
  }

  Future<void> _cadastrar() async {
    var email = '';
    var senha = '';
    final criou = await abrirFormulario(
      context,
      titulo: 'Criar conta de morador',
      campos: const [
        Campo('nome', 'Nome', 150),
        Campo('email', 'E-mail', 150),
        Campo('telefone', 'Telefone com DDD', 20, obrigatorio: false),
        Campo('senha', 'Senha', 72, senha: true),
      ],
      salvar: (dados) async {
        await AuthService().cadastrarMorador(dados);
        email = dados['email']!;
        senha = dados['senha']!;
      },
    );
    if (!criou || !mounted) return;
    // já entra com a conta recém-criada
    _email.text = email;
    _senha.text = senha;
    await _entrar();
  }

  void _abrir(Widget pagina) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => pagina));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coleta Seletiva')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.recycling, size: 56),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    validator: (v) => (v?.trim() ?? '').isEmpty
                        ? 'Informe o e-mail'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _senha,
                    obscureText: _ocultar,
                    onFieldSubmitted: (_) => _entrar(),
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      suffixIcon: IconButton(
                        tooltip: _ocultar ? 'Mostrar senha' : 'Ocultar senha',
                        icon: Icon(
                          _ocultar
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _ocultar = !_ocultar),
                      ),
                    ),
                    validator: (v) =>
                        (v ?? '').isEmpty ? 'Informe a senha' : null,
                  ),
                  if (_erro != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _erro!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _entrando ? null : _entrar,
                    child: Text(_entrando ? 'Entrando...' : 'Entrar'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _entrando ? null : _cadastrar,
                    child: const Text('Criar conta de morador'),
                  ),
                  const Divider(height: 32),
                  // consulta pública (seção 11 do PDF): não exige login
                  OutlinedButton.icon(
                    icon: const Icon(Icons.location_on_outlined),
                    label: const Text('Consultar pontos e materiais'),
                    onPressed: () => _abrir(const PontosPage()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
