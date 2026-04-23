import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/auth/login.dart';
import 'screens/marketplace/marketplace.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const UniVaultApp());
}

class UniVaultApp extends StatefulWidget {
  const UniVaultApp({super.key});

  @override
  State<UniVaultApp> createState() => _UniVaultAppState();
}

class _UniVaultAppState extends State<UniVaultApp> {
  int credits = 5;
  bool loggedIn = false;

  void updateCredits(int newCredits) {
    setState(() {
      credits = newCredits;
    });
  }

  void loginSuccess() {
    setState(() {
      loggedIn = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniVault FEUP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFB71C1C),
        scaffoldBackgroundColor: Colors.grey[50],
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB71C1C),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: loggedIn
          ? MarketplaceScreen(
        credits: credits,
        onCreditsChanged: updateCredits,
      )
          : LoginScreen(
        onLoginSuccess: loginSuccess,
      ),
    );
  }
}