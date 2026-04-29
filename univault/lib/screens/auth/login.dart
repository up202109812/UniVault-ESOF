import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onLoginSuccess;

  const LoginScreen({super.key, this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isRegistering = false;
  bool _isLinking = false;

  // Verifica se existe utilizador anónimo atual
  User? get _currentUser => FirebaseAuth.instance.currentUser;
  bool get _hasAnonymous => _currentUser != null && _currentUser!.isAnonymous;

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Preenche email e password');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      widget.onLoginSuccess?.call();
    } on FirebaseAuthException catch (e) {
      String msg = 'Erro de login';
      if (e.code == 'user-not-found') msg = 'Utilizador não encontrado';
      else if (e.code == 'wrong-password') msg = 'Password errada';
      else if (e.code == 'invalid-email') msg = 'Email inválido';
      _showSnack(msg);
    } catch (e) {
      _showSnack('Erro: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRegister() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Preenche email e password');
      return;
    }
    if (password.length < 6) {
      _showSnack('A password deve ter pelo menos 6 caracteres');
      return;
    }

    setState(() => _isRegistering = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      widget.onLoginSuccess?.call();
    } on FirebaseAuthException catch (e) {
      String msg = 'Erro de registo';
      if (e.code == 'email-already-in-use') msg = 'Email já registado';
      else if (e.code == 'weak-password') msg = 'Password demasiado fraca';
      else if (e.code == 'invalid-email') msg = 'Email inválido';
      _showSnack(msg);
    } catch (e) {
      _showSnack('Erro: $e');
    } finally {
      if (mounted) setState(() => _isRegistering = false);
    }
  }

  // Converte a conta anónima atual numa conta email/password
  Future<void> _handleLinkAccount() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Preenche email e password');
      return;
    }
    if (password.length < 6) {
      _showSnack('A password deve ter pelo menos 6 caracteres');
      return;
    }

    setState(() => _isLinking = true);
    try {
      final user = _currentUser;
      if (user == null || !user.isAnonymous) {
        _showSnack('Não há conta anónima para converter');
        return;
      }
      // Cria credencial de email/password
      final credential = EmailAuthProvider.credential(email: email, password: password);
      // Vincula ao utilizador anónimo
      await user.linkWithCredential(credential);
      // Agora o mesmo utilizador tem email/password
      _showSnack('Conta convertida com sucesso! Podes fazer login com estas credenciais.');
      // (Opcional) Faz logout e obriga a fazer login com as novas credenciais?
      // Melhor manter logado, mas a partir de agora já é uma conta permanente.
      widget.onLoginSuccess?.call();
    } on FirebaseAuthException catch (e) {
      String msg = 'Erro ao converter';
      if (e.code == 'email-already-in-use') msg = 'Email já está noutra conta';
      else if (e.code == 'credential-already-in-use') msg = 'Email já associado a outra conta';
      else msg = 'Erro: ${e.message}';
      _showSnack(msg);
    } catch (e) {
      _showSnack('Erro: $e');
    } finally {
      if (mounted) setState(() => _isLinking = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "UniVault",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB71C1C),
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_isLoading || _isRegistering || _isLinking) ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB71C1C),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Login", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: (_isLoading || _isRegistering || _isLinking) ? null : _handleRegister,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB71C1C),
                      side: const BorderSide(color: Color(0xFFB71C1C)),
                    ),
                    child: _isRegistering
                        ? const CircularProgressIndicator()
                        : const Text("Registar nova conta"),
                  ),
                ),
                // Botão de conversão (só aparece se existir uma conta anónima)
                if (_hasAnonymous) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: (_isLoading || _isRegistering || _isLinking) ? null : _handleLinkAccount,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                      ),
                      icon: const Icon(Icons.link),
                      label: const Text("Converter conta anónima para email"),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "A sua conta atual é anónima. Clique acima para associar email/password.",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}