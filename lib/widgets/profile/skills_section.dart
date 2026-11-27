import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../models/skill.dart';
import '../../theme/app_theme.dart';
import 'profile_section_card.dart';

/// Skill del cursus: grafico radar con i nomi e, su richiesta,
/// l'elenco completo con livello e percentuale.
class SkillsSection extends StatefulWidget {
  final List<Skill> skills;

  const SkillsSection({required this.skills, super.key});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final sortedSkills = [...widget.skills]..sort((a, b) => b.level.compareTo(a.level));
    // Il radar ha bisogno di almeno 3 vertici: sotto, si mostra solo l'elenco.
    final bool hasRadar = sortedSkills.length >= 3;
    final bool showList = !hasRadar || _showDetails;

    return ProfileSectionCard(
      title: 'Skills',
      icon: Icons.auto_graph_rounded,
      trailing: SectionCountLabel(count: widget.skills.length),
      child: sortedSkills.isEmpty
          ? const SectionEmptyLabel(text: 'Nessuna skill disponibile')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasRadar)
                  SkillsRadar(skills: sortedSkills),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: showList
                      ? Column(
                          children: [
                            if (hasRadar) const SizedBox(height: 8),
                            for (final skill in sortedSkills) SkillTile(skill: skill),
                          ],
                        )
                      : const SizedBox(width: double.infinity),
                ),
                if (hasRadar) ...[
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => setState(() => _showDetails = !_showDetails),
                      icon: Icon(_showDetails ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                      label: Text(_showDetails ? 'Meno informazioni' : 'Più informazioni'),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

/// Grafico radar delle skill: un vertice per skill con il suo nome,
/// scala fissa da 0 al livello massimo (cerchi ogni 5 livelli).
class SkillsRadar extends StatelessWidget {
  /// Almeno 3 skill.
  final List<Skill> skills;

  const SkillsRadar({required this.skills, super.key});

  /// Va a capo a metà dei nomi lunghi, così le etichette restano compatte.
  /// Distanza dell'etichetta dal cerchio. In alto e in basso le etichette vicine
  /// sono quasi affiancate: una sì e una no viene spinta più fuori per non sovrapporsi.
  static double _labelOffset(int index, int count) {
    final double angle = 2 * math.pi * index / count - math.pi / 2;
    final bool nearVertical = math.sin(angle).abs() > 0.7;
    return nearVertical && index.isOdd ? 0.3 : 0.1;
  }

  static String _wrapLabel(String name) {
    if (name.length <= 14) return name;
    final int middle = name.length ~/ 2;
    final int before = name.lastIndexOf(' ', middle);
    final int after = name.indexOf(' ', middle);
    final int split = before == -1 ? after : (after == -1 || middle - before <= after - middle ? before : after);
    if (split == -1) return name;
    return '${name.substring(0, split)}\n${name.substring(split + 1)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Ordine alfabetico come sull'Intra: la forma non dipende dal livello.
    final ordered = [...skills]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final BorderSide grid = BorderSide(color: colorScheme.outline, width: 1);

    // Due serie invisibili fissano la scala: 0 al centro, maxLevel sul bordo.
    RadarDataSet anchor(double value) => RadarDataSet(
          dataEntries: [for (final _ in ordered) RadarEntry(value: value)],
          fillColor: Colors.transparent,
          borderColor: Colors.transparent,
          borderWidth: 0,
          entryRadius: 0,
        );

    final data = RadarChartData(
      radarShape: RadarShape.circle,
      isMinValueAtCenter: true,
      tickCount: 4,
      ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
      tickBorderData: grid,
      gridBorderData: grid,
      radarBorderData: BorderSide(color: colorScheme.outline, width: 1.5),
      radarBackgroundColor: colorScheme.surfaceContainer.withValues(alpha: 0.5),
      radarTouchData: RadarTouchData(enabled: false),
      titlePositionPercentageOffset: 0.1,
      titleTextStyle: AppTheme.mono(TextStyle(
        color: colorScheme.onSurfaceVariant,
        fontSize: 9,
        height: 1.2,
      )),
      getTitle: (index, angle) => RadarChartTitle(
        text: _wrapLabel(ordered[index].name),
        positionPercentageOffset: _labelOffset(index, ordered.length),
      ),
      dataSets: [
        RadarDataSet(
          dataEntries: [
            for (final skill in ordered)
              RadarEntry(value: skill.level.clamp(0, SkillTile.maxLevel).toDouble()),
          ],
          fillColor: colorScheme.secondary.withValues(alpha: 0.35),
          borderColor: colorScheme.secondary,
          borderWidth: 2,
          entryRadius: 3,
        ),
        anchor(0),
        anchor(SkillTile.maxLevel),
      ],
    );

    // Il padding lascia spazio alle etichette, disegnate fuori dal cerchio.
    return Semantics(
      label: 'Grafico radar delle skill',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 44),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AspectRatio(aspectRatio: 1, child: RadarChart(data)),
          ),
        ),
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
                style: AppTheme.mono(TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                )),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: percent,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: colorScheme.secondary,
          ),
        ],
      ),
    );
  }
}
