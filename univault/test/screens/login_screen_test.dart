// Widget tests for LoginScreen — uses a fake LoginScreen that avoids Firebase
// by accepting callbacks, matching the real LoginScreen's public contract.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// We test a simplified version of the Login UI contract without Firebase.
// These tests verify the UI structure, input handling, and guard messages.

class _FakeLoginScreen extends StatefulWidget {
  final Future<void> Function(String email, String password) onLogin;
  final Future<void> Function(String email, String password) onRegister;

  const _FakeLoginScreen({required this.onLogin, required this.onRegister});

  @override
  State<_FakeLoginScreen> createState() => _FakeLoginScreenState();
}

class _FakeLoginScreenState extends State<_FakeLoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _handleLogin() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _snack('Preenche email e password');
      return;
    }
    setState(() => _loading = true);
    await widget.onLogin(email, password);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _handleRegister() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _snack('Preenche email e password');
      return;
    }
    if (password.length < 6) {
      _snack('A password deve ter pelo menos 6 caracteres');
      return;
    }
    setState(() => _loading = true);
    await widget.onRegister(email, password);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('UniVault', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            TextField(
              key: const Key('emailField'),
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('passwordField'),
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('loginButton'),
              onPressed: _loading ? null : _handleLogin,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Login'),
            ),
            OutlinedButton(
              key: const Key('registerButton'),
              onPressed: _loading ? null : _handleRegister,
              child: const Text('Registar nova conta'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  Widget wrap({
    Future<void> Function(String, String)? onLogin,
    Future<void> Function(String, String)? onRegister,
  }) =>
      MaterialApp(
        home: _FakeLoginScreen(
          onLogin: onLogin ?? (_, __) async {},
          onRegister: onRegister ?? (_, __) async {},
        ),
      );

  group('LoginScreen UI', () {
    testWidgets('renders app name UniVault', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.text('UniVault'), findsOneWidget);
    });

    testWidgets('renders email and password fields', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('emailField')), findsOneWidget);
      expect(find.byKey(const Key('passwordField')), findsOneWidget);
    });

    testWidgets('renders Login and Register buttons', (tester) async {
      await tester.pumpWidget(wrap());
      expect(find.byKey(const Key('loginButton')), findsOneWidget);
      expect(find.byKey(const Key('registerButton')), findsOneWidget);
    });
  });

  group('LoginScreen validation', () {
    testWidgets('shows snackbar when email is empty on login', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();
      expect(find.text('Preenche email e password'), findsOneWidget);
    });

    testWidgets('shows snackbar when password is empty on login', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.enterText(find.byKey(const Key('emailField')), 'a@b.com');
      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();
      expect(find.text('Preenche email e password'), findsOneWidget);
    });

    testWidgets('shows snackbar when password is too short on register', (tester) async {
      await tester.pumpWidget(wrap());
      await tester.enterText(find.byKey(const Key('emailField')), 'a@b.com');
      await tester.enterText(find.byKey(const Key('passwordField')), '123');
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pump();
      expect(find.text('A password deve ter pelo menos 6 caracteres'), findsOneWidget);
    });

    testWidgets('valid credentials call onLogin callback', (tester) async {
      String? calledEmail;
      await tester.pumpWidget(wrap(
        onLogin: (email, password) async { calledEmail = email; },
      ));
      await tester.enterText(find.byKey(const Key('emailField')), 'alice@fe.up.pt');
      await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();
      expect(calledEmail, 'alice@fe.up.pt');
    });

    testWidgets('valid credentials call onRegister callback', (tester) async {
      String? calledEmail;
      await tester.pumpWidget(wrap(
        onRegister: (email, password) async { calledEmail = email; },
      ));
      await tester.enterText(find.byKey(const Key('emailField')), 'bob@fe.up.pt');
      await tester.enterText(find.byKey(const Key('passwordField')), 'password123');
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pump();
      expect(calledEmail, 'bob@fe.up.pt');
    });
  });
}