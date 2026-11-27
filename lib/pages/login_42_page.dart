import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/app_logo.dart';
import '../widgets/common/centered_form.dart';
import '../widgets/common/error_banner.dart';

class Login42Page extends StatefulWidget {
  const Login42Page({super.key});

  @override
  State<Login42Page> createState() => _Login42PageState();
}

class _Login42PageState extends State<Login42Page> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final bool isLogged = await ApiService.authorize();

    if (!mounted) return;
    if (isLogged) {
      // Il router porta alla pagina richiesta prima del login (?from=) o alla ricerca
      SessionService.signedIn();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Accesso non riuscito. Riprova.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: CenteredForm(
            children: [
              // Logo LED e scritta
              const Center(child: AppLogo(width: 160)),
              const SizedBox(height: 32),
              const AppWordmark(),
              const SizedBox(height: 8),
              Text(
                'Accedi con il tuo account 42 per continuare',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Feedback Errore
              if (_errorMessage != null) ...[
                ErrorBanner(message: _errorMessage!),
                const SizedBox(height: 16),
              ],

              // Bottone di Login con Stato di Loading
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleLogin,
                icon: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.login_rounded),
                label: const Text('Accedi con 42'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
