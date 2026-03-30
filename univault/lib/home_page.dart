import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('home_dashboard'),
      appBar: AppBar(title: const Text('UniVault')),
      body: const Center(child: Text('Welcome to UniVault!')),
    );
  }
}