import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:univault/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const String validEmail = 'test@univault.com';
  const String validPassword = 'TestPassword123!';
  const String invalidEmail = 'notregistered@univault.com';
  const String invalidPassword = 'wrongpassword';

  group('User Story 1 - User Login', () {
    setUp(() async {
      app.main();
      await Future<void>.delayed(const Duration(seconds: 2));
    });

    testWidgets(
      'Scenario 1.1 - Valid credentials redirect user to dashboard',
          (WidgetTester tester) async {
        await tester.pumpAndSettle();

        final emailField = find.byKey(const ValueKey('login_email_field'));
        final passwordField = find.byKey(const ValueKey('login_password_field'));
        final loginButton = find.byKey(const ValueKey('login_button'));

        expect(emailField, findsOneWidget);
        expect(passwordField, findsOneWidget);

        await tester.enterText(emailField, validEmail);
        await tester.enterText(passwordField, validPassword);
        await tester.tap(loginButton);
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('home_dashboard')), findsOneWidget);
        expect(loginButton, findsNothing);
      },
    );

    testWidgets(
      'Scenario 1.2 - Invalid credentials show error and stay on login page',
          (WidgetTester tester) async {
        await tester.pumpAndSettle();

        final emailField = find.byKey(const ValueKey('login_email_field'));
        final passwordField = find.byKey(const ValueKey('login_password_field'));
        final loginButton = find.byKey(const ValueKey('login_button'));

        await tester.enterText(emailField, invalidEmail);
        await tester.enterText(passwordField, invalidPassword);
        await tester.tap(loginButton);
        await tester.pumpAndSettle();

        expect(find.text('Invalid email or password'), findsOneWidget);
        expect(loginButton, findsOneWidget);
        expect(find.byKey(const ValueKey('home_dashboard')), findsNothing);
      },
    );
  });
}