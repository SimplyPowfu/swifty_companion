import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:swifty_companion/config/app_config.dart';
import '../config/app_routes.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/app_logo.dart';
import '../widgets/common/centered_form.dart';
import '../widgets/common/error_banner.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleSearch() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final String login = _searchController.text.trim().toLowerCase();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (!mounted) return;
      await context.push(AppRoutes.profileOf(login));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Utente non trovato o errore di connessione.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    // Il logout aggiorna la sessione e il router porta al login
    await ApiService.logout();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Swifty Companion'),
          actions: [
            // In DEV non c'è login, quindi nemmeno logout
            if (AppConfig.isProd)
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                tooltip: 'Esci',
                onPressed: _handleLogout,
              ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: CenteredForm(
              children: [
                // Logo e Header
                const Center(child: AppLogo(width: 120)),
                const SizedBox(height: 28),
                Text(
                  'Cerca uno studente 42',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Inserisci il login Intra per vedere il profilo',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Campo di Testo (Login)
                TextFormField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: AppTheme.mono(theme.textTheme.bodyLarge),
                  decoration: InputDecoration(
                    labelText: 'Login Intra',
                    hintText: 'es. marvin',
                    // In PROD un campo vuoto apre il profilo dell'utente loggato
                    helperText: AppConfig.isProd ? 'Lascia vuoto per vedere il tuo profilo' : null,
                    prefixIcon: const Icon(Icons.alternate_email),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Cancella',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  validator: (value) {
                    if (AppConfig.isDev && (value == null || value.trim().isEmpty)) {
                      return 'Inserisci un login valido';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _handleSearch(),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),

                // Feedback Errore
                if (_errorMessage != null) ...[
                  ErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 16),
                ],

                // Bottone di Ricerca con Stato di Loading
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleSearch,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.search_rounded),
                  label: const Text('Cerca Profilo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
