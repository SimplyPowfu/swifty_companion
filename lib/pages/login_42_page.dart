import 'package:flutter/material.dart';
import '../config/app_routes.dart';
import '../services/api_service.dart';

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
      Navigator.pushReplacementNamed(context, AppRoutes.search);
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Accesso non riuscito. Riprova.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icona e Header
              Icon(
                Icons.school_rounded,
                size: 80,
                color: colorScheme.secondary,
              ),
              const SizedBox(height: 16),
              Text(
                'Swifty Companion',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Accedi con il tuo account 42 per continuare',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Feedback Errore
              if (_errorMessage != null) ...[
                Text(
                  _errorMessage!,
                  style: TextStyle(color: colorScheme.error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],

              // Bottone di Login con Stato di Loading
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleLogin,
                icon: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login_rounded),
                label: const Text('Accedi con 42'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
