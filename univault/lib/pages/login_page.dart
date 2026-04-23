// lib/screens/sigarra_login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../services/login_service.dart';

class SigarraLoginScreen extends StatefulWidget {
  const SigarraLoginScreen({super.key});

  @override
  State<SigarraLoginScreen> createState() => _SigarraLoginScreenState();
}

class _SigarraLoginScreenState extends State<SigarraLoginScreen> {
  InAppWebViewController? webViewController;
  final sigarraService = SigarraService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sigarra Login')),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri("https://sigarra.up.pt/feup/pt/func_geral.formview"),
        ),
        initialOptions: InAppWebViewGroupOptions(
          crossPlatform: InAppWebViewOptions(
            javaScriptEnabled: true,
            incognito: false,
          ),
        ),
        onWebViewCreated: (controller) {
          webViewController = controller;
        },
        onLoadStop: (controller, url) async {
          if (url != null && url.toString().contains("YOUR_DASHBOARD_URL")) {
            final cookies = await controller.getCookies(url: url, domain: url.host);
            final sessionCookie = sigarraService.extractSessionCookie(cookies);

            if (sessionCookie != null) {
              await sigarraService.saveSession(sessionCookie);
              if (mounted) Navigator.pop(context, true);
            }
          }
        },
      ),
    );
  }
}