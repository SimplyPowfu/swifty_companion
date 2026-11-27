import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import 'api_service.dart';
import 'storage_service.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

abstract class SessionService {
  static final ValueNotifier<SessionStatus> status = ValueNotifier(SessionStatus.unknown);

  static bool get isAuthenticated => status.value == SessionStatus.authenticated;
  
  static Future<void> check() async {
    if (AppConfig.isDev) {
      await StorageService.hasValidToken();
      status.value = SessionStatus.authenticated;
      return;
    }
    try {
      final bool valid = await StorageService.hasValidToken();
      status.value = valid ? SessionStatus.authenticated : SessionStatus.unauthenticated;
    } on SessionExpiredException {
      status.value = SessionStatus.unauthenticated;
    }
  }

  static void signedIn() => status.value = SessionStatus.authenticated;

  static void signedOut() => status.value = SessionStatus.unauthenticated;
}
