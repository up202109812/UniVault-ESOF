// lib/services/sigarra_service.dart
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SigarraService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String? _sessionCookie;

  // Extract session cookie from WebView cookies
  String? extractSessionCookie(List<Cookie> cookies) {
    const sessionNames = ['JSESSIONID', 'PHPSESSID', 'SESSION'];
    for (var cookie in cookies) {
      if (sessionNames.contains(cookie.name.toUpperCase())) {
        return cookie.value;
      }
    }
    return null;
  }

  // Save session securely
  Future<void> saveSession(String sessionCookie) async {
    _sessionCookie = sessionCookie;
    await _secureStorage.write(key: 'sigarra_session', value: sessionCookie);
  }

  // Load saved session
  Future<String?> loadSession() async {
    _sessionCookie ??= await _secureStorage.read(key: 'sigarra_session');
    return _sessionCookie;
  }

  // Make authenticated request to Sigarra
  Future<http.Response> get(String url) async {
    final session = await loadSession();
    if (session == null) throw Exception('Not logged in');

    return await http.get(
      Uri.parse(url),
      headers: {
        'Cookie': session,
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      },
    );
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final session = await loadSession();
    return session != null && session.isNotEmpty;
  }

  // Logout (clear session)
  Future<void> logout() async {
    _sessionCookie = null;
    await _secureStorage.delete(key: 'sigarra_session');
  }
}