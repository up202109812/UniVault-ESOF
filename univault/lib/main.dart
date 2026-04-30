import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/auth/login.dart';
import 'screens/marketplace/marketplace.dart';
import 'screens/upload/upload.dart';
import 'screens/profile/profile.dart';
import 'services/firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          if (user == null || user.isAnonymous) {
            // Se não há utilizador ou é anónimo, mostrar LoginScreen
            return const LoginScreen();
          } else {
            return RootScreen(userId: user.uid);
          }
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class RootScreen extends StatefulWidget {
  final String userId;
  const RootScreen({super.key, required this.userId});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  // Chaves globais para aceder aos estados das telas
  final GlobalKey<MarketplaceScreenState> _marketplaceKey = GlobalKey();
  int _profileKeyValue = 0;

  int _tab = 0;
  int credits = 0;
  String userName = 'Utilizador';
  String userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        userName = user.displayName ?? user.email?.split('@').first ?? 'Utilizador';
        userEmail = user.email ?? '';
      });
    }
    await _refreshCredits();
  }

  Future<void> _refreshCredits() async {
    try {
      final balance = await FirestoreService.getStudentCredits(widget.userId);
      setState(() => credits = balance);
    } catch (e) {
      print('Erro ao carregar créditos: $e');
      setState(() => credits = 5);
    }
  }

  void _updateCredits(int newCredits) {
    setState(() => credits = newCredits);
  }

  // Método que actualiza tudo após upload
  void _refreshAll() async {
    print('🔄 _refreshAll chamado');
    _marketplaceKey.currentState?.refresh();
    setState(() {
      _profileKeyValue++;  // ← muda a chave, forçando recriação do ProfileScreen
    });
    await _refreshCredits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          MarketplaceScreen(
            key: _marketplaceKey,
            credits: credits,
            onCreditsChanged: _updateCredits,
            userId: widget.userId,
            onRefresh: _refreshAll,
          ),
          UploadScreen(
            userId: widget.userId,
            onUploadSuccess: _refreshAll,   // agora actualiza tudo
          ),
          ProfileScreen(
            key: ValueKey(_profileKeyValue),
            userId: widget.userId,
            userName: userName,
            userEmail: userEmail,
            credits: credits,
            onUpload: () => setState(() => _tab = 1),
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
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}