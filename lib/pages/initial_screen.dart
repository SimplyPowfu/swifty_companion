import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/app_logo.dart';
import '../widgets/common/centered_form.dart';

/// Verifica la sessione all'avvio e intanto copre l'app con il caricamento
/// (o con l'errore di connessione). Poi mostra [child], cioè la pagina
/// scelta dal router in base all'URL.
class InitialScreen extends StatefulWidget {
  final Widget child;

  const InitialScreen({required this.child, super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  late Future<void> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _startInit();
  }

  void _startInit() {
    setState(() {
      _sessionFuture = SessionService.check();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        // Stato di Caricamento: stesso logo dello splash nativo
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppLogo(width: 150),
                    SizedBox(height: 48),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Gestione Errore (Blocca la navigazione e mostra l'avviso)
        if (snapshot.hasError) {
          final colorScheme = Theme.of(context).colorScheme;
          return AppBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: CenteredForm(
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 80,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Connessione fallita',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}'.replaceAll('Exception: ', ''),
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _startInit,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Riprova Connessione'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Successo: la pagina del router
        return widget.child;
      },
    );
  }
}
