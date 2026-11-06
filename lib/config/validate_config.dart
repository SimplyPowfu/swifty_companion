import 'app_config.dart';

void validateConfig() {
  if (AppConfig.environment.isEmpty) {
    throw Exception('APP_ENV is not configured!');
  }

  if (AppConfig.apiUrl.isEmpty) {
    throw Exception('API_URL is not configured!');
  }
}
