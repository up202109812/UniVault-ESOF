// Unit tests for input validation logic used in Login and Register screens.
// These mirror the guards inside _handleLogin / _handleRegister.

import 'package:flutter_test/flutter_test.dart';

//  Login / Register form validation (pure Dart)
// ── Replicated validation helpers ────────────────────────────────────────────

String? validateEmail(String email) {
  if (email.isEmpty) return 'Preenche email e password';
  // Basic format check
  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailRegex.hasMatch(email)) return 'Email inválido';
  return null;
}

String? validatePassword(String password) {
  if (password.isEmpty) return 'Preenche email e password';
  if (password.length < 6) return 'A password deve ter pelo menos 6 caracteres';
  return null;
}

String? validateLoginForm(String email, String password) {
  return validateEmail(email) ?? validatePassword(password);
}

String? validateRegisterForm(String email, String password) {
  return validateEmail(email) ?? validatePassword(password);
}

void main() {
  group('validateEmail', () {
    test('empty email returns error', () {
      expect(validateEmail(''), isNotNull);
    });

    test('valid email returns null', () {
      expect(validateEmail('alice@fe.up.pt'), isNull);
    });

    test('email without @ returns error', () {
      expect(validateEmail('notanemail.com'), isNotNull);
    });

    test('email without domain returns error', () {
      expect(validateEmail('user@'), isNotNull);
    });
  });

  group('validatePassword', () {
    test('empty password returns error', () {
      expect(validatePassword(''), isNotNull);
    });

    test('password shorter than 6 chars returns error', () {
      expect(validatePassword('abc'), isNotNull);
      expect(validatePassword('12345'), isNotNull);
    });

    test('password with exactly 6 chars is valid', () {
      expect(validatePassword('abcdef'), isNull);
    });

    test('long password is valid', () {
      expect(validatePassword('supersecretpassword'), isNull);
    });
  });

  group('validateLoginForm', () {
    test('valid email + valid password returns null', () {
      expect(validateLoginForm('a@b.com', 'password123'), isNull);
    });

    test('invalid email short-circuits', () {
      expect(validateLoginForm('', 'password123'), isNotNull);
    });

    test('valid email + short password returns error', () {
      expect(validateLoginForm('a@b.com', '123'), isNotNull);
    });
  });

  group('validateRegisterForm', () {
    test('valid inputs return null', () {
      expect(validateRegisterForm('alice@fe.up.pt', 'secure1'), isNull);
    });

    test('short password is rejected', () {
      expect(validateRegisterForm('alice@fe.up.pt', 'abc'), isNotNull);
    });

    test('empty email is rejected', () {
      expect(validateRegisterForm('', 'secure1'), isNotNull);
    });
  });
}