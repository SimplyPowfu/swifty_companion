import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';

abstract class StorageService{
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _expiryMargin = Duration(seconds: 60);
  static String? _accessToken;
  static String? _refreshToken;
  static DateTime? _expiresDate;
  static Future<void>? _renewing;
  static String? get accessToken => _accessToken;
  static String? get refreshToken => _refreshToken;

  static bool get isTokenExpired {
    if (_expiresDate == null) return true;
    return DateTime.now().isAfter(_expiresDate!.subtract(_expiryMargin));
  }

  static Future<bool> saveTokens(Map<String, dynamic> data) async {
    try {
      if (AppConfig.isProd) {
        // Se 42 non ruota il refresh token si continua a usare quello attuale
        final String? newRefreshToken = data['refresh_token'] as String?;
        if (newRefreshToken != null) _refreshToken = newRefreshToken;
        if (_refreshToken == null) {
          debugPrint("🟡 [StorageService] Refresh token mancante in PROD");
          return false;
        }
      }
      final String? token = data['access_token'] as String?;
      final num? expiresInSec = data['expires_in'] as num?;
      if (token == null || expiresInSec == null) {
        debugPrint("🟡 [StorageService] access_token o expires_in nullo nel JSON");
        return false;
      }
      _accessToken = token;
      _expiresDate = DateTime.now().add(Duration(seconds: expiresInSec.toInt()));
      try {
        await _storage.write(key: 'access_token', value: _accessToken);
        await _storage.write(key: 'expires_in', value: _expiresDate!.toIso8601String());
        if (_refreshToken != null) {
          await _storage.write(key: 'refresh_token', value: _refreshToken);
        }
        debugPrint("🔵 [StorageService] Token valido ottenuto! Scadenza: $_expiresDate");
      } catch (e) {
        debugPrint("⚠️ [StorageService] Storage non disponibile. Token mantenuto in memoria per questa sessione.");
      }
      return true;
    } catch (e, stackTrace) {
      debugPrint("🔴 [StorageService] Errore critico in saveTokens: $e");
      debugPrint("🔴 [StorageService] Errore critico in saveTokens: $stackTrace");
      return false;
    }
  }

  static Future<bool> hasValidToken() async {
    if (_accessToken == null || _expiresDate == null) {
      await _loadFromStorage();
    }

    if (_accessToken == null || _expiresDate == null) {
      if (AppConfig.isDev) {
        await renewToken();
        return true;
      }
      return false;
    }
    if (AppConfig.isProd && _refreshToken == null) return false;
    if (isTokenExpired) {
      await renewToken();
    }
    return true;
  }

  /// Rinnova l'access token (refresh in PROD, client_credentials in DEV).
  /// Le chiamate concorrenti attendono lo stesso rinnovo: con la rotazione
  /// del refresh token due refresh in parallelo si invaliderebbero a vicenda.
  static Future<void> renewToken() {
    return _renewing ??= ApiService.autenticate().whenComplete(() => _renewing = null);
  }

  static Future<void> _loadFromStorage() async {
    try {
      final String? token = await _storage.read(key: 'access_token');
      final String? expiresString = await _storage.read(key: 'expires_in');
      final String? refreshString = await _storage.read(key: 'refresh_token');

      _accessToken = token;
      _expiresDate = expiresString == null ? null : DateTime.tryParse(expiresString);
      _refreshToken = refreshString;
    } catch (e) {
      debugPrint("⚠️ [StorageService] Lettura dello storage fallita: $e");
    }
  }
  
  static void expireToken() { //funzione che fa scadere il token e prova il refresh dei token
    _expiresDate = DateTime(1999);
  }

  static Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _expiresDate = null;

    try {
      await _storage.deleteAll();
      debugPrint("🔵 Logout effettuato: Tutti i token rimossi.");
    } catch (e) {
      debugPrint("⚠️ [StorageService] Storage non disponibile: token rimossi solo dalla memoria. $e");
    }
  }
}