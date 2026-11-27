import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'profile_section_card.dart';

/// Livello del cursus con barra di avanzamento verso il livello successivo.
class LevelCard extends StatelessWidget {
  final double level;

  const LevelCard({required this.level, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final int currentLevel = level.floor();
    final double progress = level - currentLevel;
    final TextStyle labelStyle = AppTheme.mono(
      theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
    );

    return ProfileSectionCard(
      title: 'Livello',
      icon: Icons.trending_up_rounded,
      trailing: Text(
        level.toStringAsFixed(2),
        style: AppTheme.mono(theme.textTheme.titleLarge?.copyWith(
          color: colorScheme.secondary,
          fontWeight: FontWeight.bold,
        )),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
            color: colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Lv. $currentLevel', style: labelStyle),
              Text('${(progress * 100).round()}%', style: labelStyle),
              Text('Lv. ${currentLevel + 1}', style: labelStyle),
            ],
          ),
        ],
      ),
    );
  }
}
