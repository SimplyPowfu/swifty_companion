import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Riga di statistiche rapide: wallet e punti correzione.
class ProfileStatsRow extends StatelessWidget {
  final int wallet;
  final int evaluationPoints;

  const ProfileStatsRow({
    required this.wallet,
    required this.evaluationPoints,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Wallet',
            value: '$wallet ₳',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: Icons.fact_check_rounded,
            label: 'Punti correzione',
            value: '$evaluationPoints',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        children: [
          Icon(icon, color: colorScheme.secondary),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTheme.mono(theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            )),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
