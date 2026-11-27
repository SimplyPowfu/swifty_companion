import 'package:go_router/go_router.dart';
import '../config/app_config.dart';
import '../config/app_routes.dart';
import '../pages/login_42_page.dart';
import '../pages/not_found_page.dart';
import '../pages/profile_page.dart';
import '../pages/search_page.dart';
import '../services/session_service.dart';

abstract class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.search,
    refreshListenable: SessionService.status,
    redirect: _redirect,
    errorBuilder: (_, state) => NotFoundPage(location: state.uri.path),
    routes: [
      GoRoute(
        path: AppRoutes.initial,
        redirect: (_, _) => AppRoutes.search,
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const Login42Page(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (_, _) => const SearchPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        redirect: (_, _) => AppRoutes.myProfile,
      ),
      GoRoute(
        path: '${AppRoutes.profile}/:login',
        builder: (_, state) => ProfilePage(login: state.pathParameters['login']!),
      ),
    ],
  );

  static String? _redirect(_, GoRouterState state) {
    if (SessionService.status.value == SessionStatus.unknown) return null;

    final String location = state.uri.path;
    final bool atLogin = location == AppRoutes.login;

    if (AppConfig.isDev) {
      if (atLogin || location == AppRoutes.myProfile) return AppRoutes.search;
      return null;
    }

    if (!SessionService.isAuthenticated) {
      if (atLogin) return null;
      final bool keepFrom = location != AppRoutes.initial && location != AppRoutes.search;
      return Uri(
        path: AppRoutes.login,
        queryParameters: keepFrom ? {'from': state.uri.toString()} : null,
      ).toString();
    }

    if (atLogin) {
      final String? from = state.uri.queryParameters['from'];
      return (from != null && from.startsWith('/')) ? from : AppRoutes.search;
    }
    return null;
  }
}
