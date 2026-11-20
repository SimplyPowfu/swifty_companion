import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/app_routes.dart';
import '../pages/search_page.dart';
import '../pages/login_42_page.dart';
import '../pages/profile_page.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

abstract class AppRouter {
  static Future<Widget> getInitialScreen() async {
    if (AppConfig.isDev) {
      await StorageService.hasValidToken();
      return const SearchPage();
    } else {
      try {
        if (await StorageService.hasValidToken()) {
          return const SearchPage();
        }
      } on SessionExpiredException {
        // Refresh token non più valido: il logout è già stato fatto, si rifà il login.
        // Gli errori di rete invece arrivano a InitialScreen, che mostra "Riprova".
      }
      return const Login42Page();
    }
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const Login42Page(),
          settings: settings,
        );

      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => const SearchPage(),
          settings: settings,
        );

      case AppRoutes.profile:
        final loginArg = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => ProfilePage(userName: loginArg ?? ''),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Rotta non trovata: ${settings.name}'),
            ),
          ),
        );
    }
  }
}