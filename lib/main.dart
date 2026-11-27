import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'config/app_config.dart';
import 'config/app_router.dart';
import 'pages/initial_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web: URL senza "#" (/profile/marvin). Fuori dal web non fa nulla.
  usePathUrlStrategy();
  // Anche push/pop aggiornano l'URL, così F5 riapre la pagina corrente
  GoRouter.optionURLReflectsImperativeAPIs = true;
  await dotenv.load(fileName: ".env");
  AppConfig.validateConfig();
  runApp(const SwiftyCompanionApp());
}

class SwiftyCompanionApp extends StatelessWidget {
  const SwiftyCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Swifty Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: AppRouter.router,
      builder: (_, child) => InitialScreen(child: child!),
    );
  }
}
