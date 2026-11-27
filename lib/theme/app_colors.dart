import 'package:flutter/material.dart';

/// Palette dell'app: unica fonte dei colori, usata da [AppTheme]
/// e dai widget che hanno bisogno di colori fuori dalla ColorScheme.
abstract class AppColors {
  // Primary
  static const Color primary = Color(0xFF425DD4); // Blu per CTA e logo LED
  static const Color onPrimary = Color(0xFFFFFFFF); // Testo bianco su primary (contrasto 5.6:1)
  static const Color primaryContainer = Color(0xFF193B6E); // Sfondo badge
  static const Color onPrimaryContainer = Color(0xFFD6E4FF);

  // Secondary
  static const Color secondary = Color(0xFF7CACF8); // Blu morbido: icone, grafici, accenti
  static const Color onSecondary = Color(0xFF002D5E);
  static const Color secondaryContainer = Color(0xFF0F2B48);
  static const Color onSecondaryContainer = Color(0xFFCCE5FF);

  // Sfondi e superfici
  static const Color surface = Color(0xFF0B0E14); // Sfondo principale
  static const Color surfaceContainerLow = Color(0xFF121721); // Card
  static const Color surfaceContainer = Color(0xFF1A212D); // Card rialzate, dialoghi
  static const Color surfaceContainerHigh = Color(0xFF242C3C); // Tracce delle barre, chip attive

  // Testi e bordi
  static const Color onSurface = Color(0xFFF0F4F9); // Testo primario
  static const Color onSurfaceVariant = Color(0xFFC4C7C5); // Testo secondario
  static const Color outline = Color(0xFF2E3646); // Bordi
  static const Color outlineVariant = Color(0xFF1E2430); // Divider

  // Stati
  static const Color success = Color(0xFF7BD88F); // Progetto validato
  static const Color warning = Color(0xFFF5C26B); // In attesa di correzione
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF3B1518); // Sfondo dei box di errore
}
