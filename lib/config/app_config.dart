import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class AppConfig {
  static const String environment = String.fromEnvironment('APP_ENV', defaultValue: 'development');
  static const String _localRedirectUri = String.fromEnvironment('REDIRECT_URI', defaultValue: 'http://localhost:8080/callback');
  static const String _mobileCallbackScheme = 'swiftycompanion';
  static const String apiUrl = String.fromEnvironment('42API_URL', defaultValue: 'https://api.intra.42.fr');

  static final String uid = dotenv.env['UID'] ?? '';
  static final String uidSecret = dotenv.env['UID_SECRET'] ?? '';

  static bool get isDev => environment == 'development';
  static bool get isProd => environment == 'production';

  static bool get _usesLocalRedirect =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.windows;

  static String get redirectUri =>
      _usesLocalRedirect ? _localRedirectUri : '$_mobileCallbackScheme://callback';

  // Web: ignorato dal plugin ma deve essere uno schema valido (es. "http").
  // Linux/Windows: origin del server locale (http://localhost:{port}).
  static String get callbackUrlScheme {
    if (kIsWeb) return Uri.parse(_localRedirectUri).scheme;
    return _usesLocalRedirect ? Uri.parse(_localRedirectUri).origin : _mobileCallbackScheme;
  }

  static void validateConfig() {
    if (environment.isEmpty) {
      throw Exception('APP_ENV is not configured!');
    }
    if (apiUrl.isEmpty) {
      throw Exception('API_URL is not configured!');
    }
    if (uid.isEmpty || uidSecret.isEmpty) {
      throw Exception('UID is not configured!');
    }
  }
}

