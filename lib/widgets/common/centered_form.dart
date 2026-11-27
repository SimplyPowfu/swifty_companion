import 'package:flutter/material.dart';

/// Contenuto centrato, scrollabile e con larghezza massima:
/// su schermi piccoli o in orizzontale scorre invece di andare in overflow,
/// su tablet e desktop non si allarga a tutto schermo.
class CenteredForm extends StatelessWidget {
  static const double maxWidth = 440;

  final List<Widget> children;

  const CenteredForm({required this.children, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}
