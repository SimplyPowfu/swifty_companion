import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'config/app_config.dart';
import 'config/app_router.dart';
import 'pages/initial_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  AppConfig.validateConfig();
  runApp(const SwiftyCompanionApp());
}

class SwiftyCompanionApp extends StatelessWidget {
  const SwiftyCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Swifty Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          brightness: Brightness.dark,
          // Sfondi e Superfici
          surface: Color.fromARGB(255, 11, 14, 20), // Sfondo principale ultra scuro (#0B0E14)
          surfaceContainerLow: Color.fromARGB(255, 18, 23, 33), // Card e container livello 1 (#121721)
          surfaceContainer: Color.fromARGB(255, 26, 33, 45), // Card rialzate, dialoghi (#1A212D)
          surfaceContainerHigh: Color.fromARGB(255, 36, 44, 60), // Hover state o chip attive (#242C3C)
          // Primary
          primary: Color.fromARGB(255, 66, 93, 212), // Blu luminoso per CTA (#4C8DF6)
          onPrimary: Color.fromARGB(255, 0, 28, 59), // Testo scuro su bottoni (#001C3B)
          primaryContainer: Color.fromARGB(255, 25, 59, 110), // Sfondo badge o secondary CTA (#193B6E)
          onPrimaryContainer: Color.fromARGB(255, 214, 228, 255), // Testo su primaryContainer (#D6E4FF)
          // Secondary
          secondary: Color.fromARGB(255, 124, 172, 248), // Blu secondario più morbido (#7CACF8)
          onSecondary: Color.fromARGB(255, 0, 45, 94), // Testo su sfondi secondari (#002D5E)
          secondaryContainer: Color.fromARGB(255, 15, 43, 72), // Sfondo chip selezionate (#0F2B48)
          onSecondaryContainer: Color.fromARGB(255, 204, 229, 255), // Testo su secondaryContainer (#CCE5FF)
          // Testi ed Elementi di Interfaccia
          onSurface: Color.fromARGB(255, 240, 244, 249), // Testo primario bianco "soft" (#F0F4F9)
          onSurfaceVariant: Color.fromARGB(255, 196, 199, 197), // Testo secondario grigio (#C4C7C5)
          outline: Color.fromARGB(255, 46, 54, 70), // Bordo/Divider sottile (#2E3646)
          outlineVariant: Color.fromARGB(255, 30, 36, 48), // Divider ancora più discreto (#1E2430)
          // Feedback & Stati
          error: Color.fromARGB(255, 255, 180, 171), // Rosso per errori (#FFB4AB)
          onError: Color.fromARGB(255, 105, 0, 5), // Testo su sfondi di errore (#690005)
        ),
        useMaterial3: true,
      ),
      home: const InitialScreen(),
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}