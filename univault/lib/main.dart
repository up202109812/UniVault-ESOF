// lib/main.dart
import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'services/login_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sigarra App',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final sigarraService = SigarraService();
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final loggedIn = await sigarraService.isLoggedIn();
    setState(() => isLoggedIn = loggedIn);
  }

  Future<void> _login() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SigarraLoginScreen()),
    );
    if (result == true) {
      setState(() => isLoggedIn = true);
    }
  }

  Future<void> _fetchData() async {
    try {
      final response = await sigarraService.get(
        'https://sigarra.up.pt/feup/pt/estudantes.consultar_dados',
      );
      print('Student data: ${response.body}');
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sigarra App')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(isLoggedIn ? '✅ Logged in' : '❌ Not logged in'),
            const SizedBox(height: 20),
            if (!isLoggedIn)
              ElevatedButton(
                onPressed: _login,
                child: const Text('Login to Sigarra'),
              ),
            if (isLoggedIn)
              ElevatedButton(
                onPressed: _fetchData,
                child: const Text('Fetch Student Data'),
              ),
          ],
        ),
      ),
    );
  }
}