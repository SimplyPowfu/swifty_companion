import 'package:flutter/material.dart';
import '../../models/user.dart';
import 'profile_section_card.dart';

/// Informazioni anagrafiche: email, postazione, campus e piscina.
class ProfileInfoCard extends StatelessWidget {
  final User user;

  const ProfileInfoCard({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    final String campus = user.campus.isEmpty
        ? '-'
        : user.campus.map((c) => c.name).join(', ');
    final String pool = [user.poolMonth, user.poolYear]
        .whereType<String>()
        .join(' ');

    return ProfileSectionCard(
      title: 'Informazioni',
      icon: Icons.info_outline_rounded,
      child: Column(
        children: [
          _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user.email),
          _InfoRow(
            icon: Icons.desktop_windows_outlined,
            label: 'Postazione',
            value: user.location ?? 'Non disponibile',
          ),
          _InfoRow(icon: Icons.location_city_outlined, label: 'Campus', value: campus),
          _InfoRow(
            icon: Icons.pool_outlined,
            label: 'Piscina',
            value: pool.isEmpty ? '-' : pool,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: colorScheme.onSurfaceVariant)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
