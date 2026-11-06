class AppConfig {
  static const String environment = String.fromEnvironment('APP_ENV');

  static const String apiUrl = String.fromEnvironment('42API_URL');

  static bool get isDevelopment => environment == 'development';

  static bool get isProduction => environment == 'production';
}
