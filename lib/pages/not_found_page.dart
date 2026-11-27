import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/centered_form.dart';

/// Pagina 404 per gli URL che non corrispondono a nessuna rotta.
class NotFoundPage extends StatelessWidget {
  final String location;

  const NotFoundPage({required this.location, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: CenteredForm(
            children: [
              Icon(Icons.explore_off_rounded, size: 80, color: colorScheme.secondary),
              const SizedBox(height: 16),
              Text(
                '404',
                style: AppTheme.mono(theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  shadows: const [Shadow(color: AppColors.primary, blurRadius: 18)],
                )),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pagina non trovata',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                location,
                style: AppTheme.mono(TextStyle(color: colorScheme.onSurfaceVariant)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => context.go(AppRoutes.search),
                icon: const Icon(Icons.search_rounded),
                label: const Text('Torna alla ricerca'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
