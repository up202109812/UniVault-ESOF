import 'package:flutter/material.dart';
import 'screens/marketplace/marketplace.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int credits = 5;

  void updateCredits(int newCredits) {
    setState(() {
      credits = newCredits;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniVault',
      theme: ThemeData(primarySwatch: Colors.red),
      home: MarketplaceScreen(
        credits: credits,
        onCreditsChanged: updateCredits,
      ),
    );
  }
}