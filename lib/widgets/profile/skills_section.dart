import 'package:flutter/material.dart';
import '../../models/skill.dart';
import 'profile_section_card.dart';

/// Elenco delle skill del cursus, ordinate per livello decrescente.
class SkillsSection extends StatelessWidget {
  final List<Skill> skills;

  const SkillsSection({required this.skills, super.key});

  @override
  Widget build(BuildContext context) {
    final sortedSkills = [...skills]..sort((a, b) => b.level.compareTo(a.level));

    return ProfileSectionCard(
      title: 'Skills',
      icon: Icons.auto_graph_rounded,
      trailing: SectionCountLabel(count: skills.length),
      child: sortedSkills.isEmpty
          ? const SectionEmptyLabel(text: 'Nessuna skill disponibile')
          : Column(
              children: [
                for (final skill in sortedSkills) SkillTile(skill: skill),
              ],
            ),
    );
  }
}

/// Singola skill: nome, livello e percentuale rispetto al livello massimo.
class SkillTile extends StatelessWidget {
  static const double maxLevel = 20;

  final Skill skill;

  const SkillTile({required this.skill, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final double percent = (skill.level / maxLevel).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(skill.name, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              Text(
                '${skill.level.toStringAsFixed(2)} · ${(percent * 100).round()}%',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: percent,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: colorScheme.secondary,
            backgroundColor: colorScheme.surfaceContainerHigh,
          ),
        ],
      ),
    );
  }
}
