import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/app_routes.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/common/app_background.dart';
import '../widgets/profile/profile_widgets.dart';

/// Profilo di uno studente, diviso in tre sezioni (profilo, progetti, skill)
/// scelte dalla barra di navigazione in basso.
class ProfilePage extends StatefulWidget {
  /// Login dello studente preso dall'URL; [AppRoutes.me] = utente loggato.
  final String login;

  const ProfilePage({required this.login, super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<User?> _userFuture;
  _ProfileTab _tab = _ProfileTab.profile;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    final String login = widget.login.trim().toLowerCase();
    debugPrint("🔵 Ricevuto user da cercare: $login");
    // Sessione scaduta (solo PROD): il logout porta già al login tramite il router
    _userFuture = ApiService.getUser(login == AppRoutes.me ? null : login);
  }

  void _retry() => setState(_loadUser);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _userFuture,
      builder: (context, snapshot) {
        final User? user = snapshot.connectionState == ConnectionState.done ? snapshot.data : null;

        return AppBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: const Text('Profilo'),
              // Aperto direttamente dall'URL non c'è una pagina sotto: si torna alla ricerca
              leading: context.canPop()
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      tooltip: 'Ricerca',
                      onPressed: () => context.go(AppRoutes.search),
                    ),
            ),
            body: SafeArea(child: _buildBody(snapshot)),
            bottomNavigationBar: user == null
                ? null
                : DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outline)),
                    ),
                    child: NavigationBar(
                      selectedIndex: _tab.index,
                      onDestinationSelected: (index) =>
                          setState(() => _tab = _ProfileTab.values[index]),
                      destinations: [
                        for (final tab in _ProfileTab.values)
                          NavigationDestination(
                            icon: Icon(tab.icon),
                            selectedIcon: Icon(tab.selectedIcon),
                            label: tab.label,
                          ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildBody(AsyncSnapshot<User?> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting ||
        snapshot.error is SessionExpiredException) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return ProfileErrorView(
        message: '${snapshot.error}'.replaceAll('Exception: ', ''),
        onRetry: _retry,
      );
    }

    final User? user = snapshot.data;
    if (user == null) {
      return ProfileErrorView(
        message: 'Utente non trovato',
        onRetry: _retry,
      );
    }

    // IndexedStack mantiene scroll e stato di ogni sezione cambiando scheda
    return IndexedStack(
      index: _tab.index,
      children: [
        _ProfileTabList(children: [
          ProfileHeader(user: user),
          const SizedBox(height: 24),
          LevelCard(level: user.level),
          const SizedBox(height: 16),
          ProfileStatsRow(
            wallet: user.wallet,
            evaluationPoints: user.evaluationPoints,
          ),
          const SizedBox(height: 16),
          ProfileInfoCard(user: user),
        ]),
        _ProfileTabList(children: [ProjectsSection(projects: user.projects)]),
        _ProfileTabList(children: [SkillsSection(skills: user.skills)]),
      ],
    );
  }
}

enum _ProfileTab {
  profile('Profilo', Icons.person_outline_rounded, Icons.person_rounded),
  projects('Progetti', Icons.folder_open_outlined, Icons.folder_open_rounded),
  skills('Skill', Icons.auto_graph_outlined, Icons.auto_graph_rounded);

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _ProfileTab(this.label, this.icon, this.selectedIcon);
}

/// Contenuto scrollabile di una sezione del profilo.
/// Su schermi larghi resta centrato con una larghezza massima.
class _ProfileTabList extends StatelessWidget {
  static const double maxContentWidth = 640;

  final List<Widget> children;

  const _ProfileTabList({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double horizontal = math.max(16, (constraints.maxWidth - maxContentWidth) / 2);
        return ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 24),
          children: children,
        );
      },
    );
  }
}
