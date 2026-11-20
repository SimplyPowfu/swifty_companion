import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/app_config.dart';

class Login42Page extends StatefulWidget {
  const Login42Page({super.key});

  @override
  State<Login42Page> createState() => _Login42PageState();
}

class _Login42PageState extends State<Login42Page> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // 1. Costruzione dell'URL di autorizzazione OAuth 42
    final Uri authUrl = Uri.https(
      'api.intra.42.fr',
      '/oauth/authorize',
      {
        'client_id': AppConfig.uid,
        'redirect_uri': AppConfig.redirectUri, // es. "http://localhost:8080/callback" o "swiftycompanion://oauth-callback"
        'response_type': 'code',
        'scope': 'public',
      },
    );

    // 2. Inizializzazione e configurazione del WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint("🔴 [Login42Page] Errore caricamento WebView: ${error.description}");
            setState(() {
              _isLoading = false;
              _errorMessage = "Impossibile caricare la pagina di login di 42.";
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            // 3. Intercettazione dell'URL di Callback
            if (request.url.startsWith(AppConfig.redirectUri)) {
              final Uri uri = Uri.parse(request.url);
              final String? code = uri.queryParameters['code'];
              final String? error = uri.queryParameters['error'];

              if (code != null && code.isNotEmpty) {
                debugPrint("🔵 [Login42Page] Codice OAuth intercettato: $code");
                // Chiude la WebView e restituisce il 'code' alla schermata chiamante
                Navigator.pop(context, code);
              } else if (error != null) {
                debugPrint("🔴 [Login42Page] Autorizzazione negata dall'utente: $error");
                Navigator.pop(context, null);
              }

              // Blocca il caricamento dell'URL di callback nella WebView
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(authUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accedi con 42'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Render della WebView
          if (_errorMessage == null)
            WebViewWidget(controller: _controller),

          // Feedback di Errore
          if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _controller.reload(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Riprova'),
                    ),
                  ],
                ),
              ),
            ),

          // Indicatore di Caricamento
          if (_isLoading && _errorMessage == null)
            const LinearProgressIndicator(),
        ],
      ),
    );
  }
}