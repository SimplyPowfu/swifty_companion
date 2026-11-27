import 'package:flutter/material.dart';
import '../../models/project.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'profile_section_card.dart';

/// Elenco dei progetti raggruppati per progetto: ogni gruppo mostra l'ultimo
/// tentativo e, se ce ne sono altri, li rende visibili espandendo la riga.
/// Prima i progetti in corso, poi quelli conclusi.
class ProjectsSection extends StatelessWidget {
  final List<Project> projects;

  const ProjectsSection({required this.projects, super.key});

  /// Raggruppa i tentativi per progetto, ordinati dal più recente
  /// (teamId più alto) al più vecchio.
  static List<List<Project>> groupAttempts(List<Project> projects) {
    final Map<String, List<Project>> groups = {};
    for (final project in projects) {
      final String key = project.slug.isEmpty ? project.name : project.slug;
      groups.putIfAbsent(key, () => []).add(project);
    }
    for (final attempts in groups.values) {
      attempts.sort((a, b) => b.teamId.compareTo(a.teamId));
    }
    return groups.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final groups = groupAttempts(projects);
    final orderedGroups = [
      ...groups.where((g) => g.first.status != 'finished'),
      ...groups.where((g) => g.first.status == 'finished'),
    ];

    return ProfileSectionCard(
      title: 'Progetti',
      icon: Icons.folder_open_rounded,
      trailing: SectionCountLabel(count: orderedGroups.length),
      child: orderedGroups.isEmpty
          ? const SectionEmptyLabel(text: 'Nessun progetto disponibile')
          : Column(
              children: [
                for (final attempts in orderedGroups)
                  ProjectTile(attempts: attempts),
              ],
            ),
    );
  }
}

/// Riga di un progetto: mostra l'ultimo tentativo e, se il progetto
/// è stato rifatto, diventa espandibile con l'elenco dei tentativi precedenti.
class ProjectTile extends StatelessWidget {
  /// Tentativi dello stesso progetto, dal più recente al più vecchio.
  final List<Project> attempts;

  const ProjectTile({required this.attempts, super.key});

  @override
  Widget build(BuildContext context) {
    final latest = attempts.first;
    final previous = attempts.skip(1).toList();

    if (previous.isEmpty) {
      return _ProjectAttemptTile(project: latest, title: latest.name);
    }

    final colorScheme = Theme.of(context).colorScheme;
    final status = _ProjectStatus(latest, colorScheme);

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(left: 40),
      dense: true,
      shape: const Border(),
      collapsedShape: const Border(),
      leading: Icon(status.icon, color: status.color),
      title: Text(latest.name, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${status.label} · ${attempts.length} tentativi',
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (latest.finalMark != null) _MarkLabel(mark: latest.finalMark!, color: status.color),
          const SizedBox(width: 4),
          Icon(Icons.expand_more_rounded, color: colorScheme.onSurfaceVariant),
        ],
      ),
      children: [
        for (final (index, attempt) in previous.indexed)
          _ProjectAttemptTile(
            project: attempt,
            title: 'Tentativo ${previous.length - index}',
          ),
      ],
    );
  }
}

/// Singolo tentativo: stato (icona + etichetta) e voto finale.
class _ProjectAttemptTile extends StatelessWidget {
  final Project project;
  final String title;

  const _ProjectAttemptTile({required this.project, required this.title});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final status = _ProjectStatus(project, colorScheme);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(status.icon, color: status.color),
      title: Text(title, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        status.label,
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      trailing: project.finalMark == null
          ? null
          : _MarkLabel(mark: project.finalMark!, color: status.color),
    );
  }
}

class _MarkLabel extends StatelessWidget {
  final int mark;
  final Color color;

  const _MarkLabel({required this.mark, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      '$mark',
      style: AppTheme.mono(TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      )),
    );
  }
}

/// Icona, colore ed etichetta che rappresentano lo stato di un tentativo.
class _ProjectStatus {
  final IconData icon;
  final Color color;
  final String label;

  factory _ProjectStatus(Project project, ColorScheme colorScheme) {
    if (project.status == 'waiting_for_correction') {
      return _ProjectStatus._(
        Icons.pending_rounded,
        AppColors.warning,
        _inProgressLabel(project.status),
      );
    }
    if (project.status != 'finished') {
      return _ProjectStatus._(
        Icons.hourglass_top_rounded,
        colorScheme.secondary,
        _inProgressLabel(project.status),
      );
    }
    if (project.validated == true) {
      return const _ProjectStatus._(Icons.check_circle_rounded, AppColors.success, 'Validato');
    }
    if (project.validated == false) {
      return _ProjectStatus._(Icons.cancel_rounded, colorScheme.error, 'Fallito');
    }
    return _ProjectStatus._(
      Icons.help_outline_rounded,
      colorScheme.onSurfaceVariant,
      'Completato',
    );
  }

  const _ProjectStatus._(this.icon, this.color, this.label);

  static String _inProgressLabel(String status) {
    switch (status) {
      case 'in_progress':
        return 'In corso';
      case 'searching_a_group':
        return 'In cerca di un gruppo';
      case 'creating_group':
        return 'Creazione gruppo';
      case 'waiting_for_correction':
        return 'In attesa di correzione';
      case 'parent':
        return 'Progetto padre';
      default:
        return status;
    }
  }
}
