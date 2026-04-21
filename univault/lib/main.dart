import 'package:flutter/material.dart';
import 'screens/marketplace/marketplace.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int credits = 5; // créditos iniciais

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniVault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB22222)),
        useMaterial3: true,
      ),
      home: MarketplaceScreen(
        credits: credits,
        onCreditsChanged: (newCredits) {
          setState(() => credits = newCredits);
        },
      ),
    );
  }
}