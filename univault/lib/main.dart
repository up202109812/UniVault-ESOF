import 'package:flutter/material.dart';
import 'package:univault/login_page.dart';
import 'package:univault/home_page.dart';

void main() {
  runApp(const UniVaultApp());
}

class UniVaultApp extends StatelessWidget {
  const UniVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniVault',
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}