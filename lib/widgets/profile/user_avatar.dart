import 'package:flutter/material.dart';

/// Avatar circolare dell'utente con fallback a icona
/// se l'immagine manca o non si carica.
class UserAvatar extends StatelessWidget {
  final String imageUrl;
  final double size;

  const UserAvatar({
    required this.imageUrl,
    this.size = 112,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeholder = Icon(
      Icons.person_rounded,
      size: size * 0.6,
      color: colorScheme.onSurfaceVariant,
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.surfaceContainer,
        border: Border.all(color: colorScheme.primary, width: 3),
        // Alone blu come il logo LED
        boxShadow: [
          BoxShadow(color: colorScheme.primary.withValues(alpha: 0.55), blurRadius: 24),
        ],
      ),
      child: ClipOval(
        child: imageUrl.isEmpty
            ? placeholder
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                // Su web il CDN di 42 non invia header CORS: se il download
                // via fetch fallisce, Flutter ripiega su un tag <img> nativo.
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => placeholder,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
              ),
      ),
    );
  }
}
