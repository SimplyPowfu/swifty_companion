import 'package:flutter/material.dart';
import 'package:swifty_companion/config/app_config.dart';
import '../config/app_routes.dart';
import '../services/api_service.dart';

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
      await Navigator.pushNamed(context, AppRoutes.profile, arguments: login);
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
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Swifty Companion'),
        centerTitle: true,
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
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icona e Header
                const Icon(
                  Icons.person_search_rounded,
                  size: 80,
                  color: Colors.teal,
                ),
                const SizedBox(height: 16),
                Text(
                  'Cerca uno studente 42',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Campo di Testo (Login)
                TextFormField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: 'Login Intra',
                    hintText: 'es. marvin',
                    prefixIcon: const Icon(Icons.alternate_email),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ( AppConfig.isDev && (value == null || value.trim().isEmpty)) {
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade800),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Bottone di Ricerca con Stato di Loading
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSearch,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Cerca Profilo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}