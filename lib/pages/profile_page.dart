import 'package:flutter/material.dart';
import '../config/app_routes.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/profile/profile_widgets.dart';

class ProfilePage extends StatefulWidget {
  final String userName;
  const ProfilePage({required this.userName, super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<User?> _userFuture;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    debugPrint("🔵 Ricevuto user da cercare: ${widget.userName}");
    final String? searchName = widget.userName.trim().isEmpty ? null : widget.userName.trim();
    _userFuture = ApiService.getUser(searchName);
    // Sessione scaduta (solo PROD): si torna al login svuotando lo stack
    _userFuture.then((_) {}, onError: (Object error) {
      if (error is SessionExpiredException && mounted) {
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
      }
    });
  }

  void _retry() => setState(_loadUser);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilo'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: FutureBuilder<User?>(
          future: _userFuture,
          builder: (context, snapshot) {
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

            return _ProfileContent(user: user);
          },
        ),
      ),
    );
  }
}

/// Compone i blocchi del profilo in una lista scrollabile.
class _ProfileContent extends StatelessWidget {
  final User user;

  const _ProfileContent({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
        const SizedBox(height: 16),
        SkillsSection(skills: user.skills),
        const SizedBox(height: 16),
        ProjectsSection(projects: user.projects),
      ],
    );
  }
}
