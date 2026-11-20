import 'package:flutter/material.dart';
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

    return ProfileSectionCard(
      title: 'Livello',
      icon: Icons.trending_up_rounded,
      trailing: Text(
        level.toStringAsFixed(2),
        style: theme.textTheme.titleMedium?.copyWith(
          color: colorScheme.secondary,
          fontWeight: FontWeight.bold,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: colorScheme.surfaceContainerHigh,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lv. $currentLevel',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              Text(
                'Lv. ${currentLevel + 1}',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
