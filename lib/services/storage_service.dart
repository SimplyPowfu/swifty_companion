import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';

abstract class StorageService{
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static String? _accessToken; 
  static String? _refreshToken;
  static DateTime? _expiresDate;
  static String? get accessToken => _accessToken;
  static String? get refreshToken => _refreshToken;

  static bool get isTokenExpired {
    if (_expiresDate == null) return true;
    return DateTime.now().isAfter(_expiresDate!);
  }

  static Future<bool> saveTokens(Map<String, dynamic> data) async {
    try {
      if (AppConfig.isProd) {
        if (data['refresh_token'] == null) {
          debugPrint("🟡 [StorageService] Refresh token mancante in PROD");
          return false;
        }
        _refreshToken = data['refresh_token'] as String;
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
    final String? token = await _storage.read(key: 'access_token');
    final String? expiresString = await _storage.read(key: 'expires_in');
    final String? refreshString = await _storage.read(key: 'refresh_token');
      
    if (token == null || expiresString == null) {
      if (AppConfig.isDev) {await ApiService.autenticate();}
      else {return false;}
    }
    if (AppConfig.isProd && refreshString == null) return false;
    _accessToken ??= token;
    _expiresDate ??= DateTime.parse(expiresString!);
    _refreshToken ??= refreshString;
    if (isTokenExpired) {
      await ApiService.autenticate();
    }
    return true;
  }
  
  static void expireToken() { //funzione che fa scadere il token e prova il refresh dei token
    _expiresDate = DateTime(1999);
  }

  static Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _expiresDate = null;

    await _storage.deleteAll();
    debugPrint("🔵 Logout effettuato: Tutti i token rimossi.");
  }
}