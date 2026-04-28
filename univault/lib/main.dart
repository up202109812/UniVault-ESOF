import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:univault/services/firestore.dart';
import 'firebase_options.dart';
import 'screens/auth/login.dart';
import 'screens/marketplace/marketplace.dart';
import 'screens/upload/upload.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAuth.instance.signInAnonymously(); // ← add this
  runApp(const UniVaultApp());
}

class UniVaultApp extends StatelessWidget {
  const UniVaultApp({super.key});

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
      home: const RootScreen(),
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  bool loggedIn = false;
  String userId = FirebaseAuth.instance.currentUser?.uid ?? 'student_joao'; // ← use real UID
  int credits = 5;
  int _tab = 0;

  void loginSuccess() async {
    try {
      final balance = await FirestoreService.getStudentCredits(userId);
      setState(() {
        loggedIn = true;
        credits = balance;
      });
    } catch (e) {
      print('loginSuccess error: $e');
      // still log in even if credits fail
      setState(() {
        loggedIn = true;
        credits = 5;
      });
    }
  }

  void updateCredits(int newCredits) {
    setState(() => credits = newCredits);
  }

  Future<void> refreshCredits() async {
    final balance = await FirestoreService.getStudentCredits(userId);
    setState(() => credits = balance);
  }

  @override
  Widget build(BuildContext context) {
    if (!loggedIn) {
      return LoginScreen(onLoginSuccess: loginSuccess);
    }

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          MarketplaceScreen(
            credits: credits,
            onCreditsChanged: updateCredits,
          ),
          UploadScreen(
            userId: userId,
            onUploadSuccess: refreshCredits,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        selectedItemColor: const Color(0xFFB22222),
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.store_outlined),
            activeIcon: Icon(Icons.store),
            label: 'Marketplace',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.upload_file_outlined),
            activeIcon: Icon(Icons.upload_file),
            label: 'Partilhar',
          ),
        ],
      ),
    );
  }
}