import 'package:flutter/material.dart';

/// Contenitore comune per i blocchi della pagina profilo:
/// card con icona, titolo, un eventuale widget a destra e il contenuto.
class ProfileSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const ProfileSectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Colori, bordo e raggio arrivano da cardTheme (AppTheme)
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Contatore mostrato a destra del titolo di una sezione.
class SectionCountLabel extends StatelessWidget {
  final int count;

  const SectionCountLabel({required this.count, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      '$count',
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}

/// Stato vuoto di una sezione: cartella vuota e testo.
class SectionEmptyLabel extends StatelessWidget {
  final String text;

  const SectionEmptyLabel({required this.text, super.key});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Icon(Icons.folder_open_outlined, size: 56, color: color.withValues(alpha: 0.7)),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: color), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
