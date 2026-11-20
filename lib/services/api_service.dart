import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;
import 'package:swifty_companion/models/user.dart';
import '../config/app_config.dart';
import '../services/storage_service.dart';


class SessionExpiredException implements Exception {
  const SessionExpiredException();
  @override
  String toString() => 'Sessione scaduta, effettua di nuovo il login.';
}


abstract class ApiService{
  static Future <void> autenticate([String? code]) async {
    final url = Uri.parse('${AppConfig.apiUrl}/oauth/token');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: _buildBody(code),
      );
      debugPrint("🔵 [autenticate] response oauth/token ${response.body}. status Code ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final isSaved = await StorageService.saveTokens(data);
        if (!isSaved) {
          throw Exception('Errore durante il salvataggio dei token nello storage.');
        }
      } else if (_isRefresh(code) && (response.statusCode == 400 || response.statusCode == 401)) {
        // Refresh token rifiutato da 42 (invalid_grant): la sessione è finita
        await StorageService.logout();
        throw const SessionExpiredException();
      } else {
        throw Exception('Autenticazione fallita (${response.statusCode}): ${response.body}');
      }
    } on SocketException {
      throw Exception('Nessuna connessione a Internet o server 42 non raggiungibile.');
    } on http.ClientException {
      // Sul web gli errori di rete arrivano come ClientException, non SocketException
      throw Exception('Nessuna connessione a Internet o server 42 non raggiungibile.');
    } catch (e, stackTrace) {
      debugPrint("🔵 [autenticate] eccezione e:$e");
      debugPrint("🔵 [autenticate] eccezione stackTrace:$stackTrace");
      rethrow;
    }
  }

  static Future <bool> authorize() async {
    final url = Uri.https('api.intra.42.fr', '/oauth/authorize', {
      'client_id': AppConfig.uid,
      'redirect_uri': AppConfig.redirectUri, 
      'response_type': 'code',
      'scope': 'public', 
    });
    try {
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: AppConfig.callbackUrlScheme,
        // Per Linux/Windows: browser di sistema + server locale, senza WebKitGTK/WebView2
        options: const FlutterWebAuth2Options(useWebview: false),
      );
      final code = Uri.parse(result).queryParameters['code'];
      
      if (code == null || code.isEmpty) {
        debugPrint('Errore: Nessun codice ricevuto');
        return false;
      }
      await autenticate(code);
      return true;
    } catch (e) {
      debugPrint('Errore durante il login: $e');
      return false;
    }
  }
  
  static bool _isRefresh(String? code) => AppConfig.isProd && code == null;

  static Object _buildBody(String? code) {
    Object body;
    if (AppConfig.isDev) {
      body = {
        'grant_type': 'client_credentials',
        'client_id': AppConfig.uid,
        'client_secret': AppConfig.uidSecret,
      };
    }
    else if (code != null) {
      body = {
        'grant_type': 'authorization_code',
        'client_id': AppConfig.uid,
        'client_secret': AppConfig.uidSecret,
        'code': code,
        'redirect_uri': AppConfig.redirectUri,
      };
    }
    else {
      body = {
        'grant_type': 'refresh_token',
        'client_id': AppConfig.uid,
        'client_secret': AppConfig.uidSecret,
        "refresh_token": StorageService.refreshToken
      };
    }
    return body;
  }

  static Future <User?> getUser([String? name]) async {
    final url = Uri.parse('${AppConfig.apiUrl}/v2/${name == null ? 'me' : 'users/$name' }');
    try {
      if (!await StorageService.hasValidToken()) {
        throw const SessionExpiredException();
      }
      final response = await _authorizedGet(url);
      debugPrint("🔵 [getUser] response /v2/users/$name ${response.body}. status Code ${response.statusCode}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return await _buildUser(data);
      } else if (response.statusCode == 404) {
        throw Exception("User not found");
      }else {
        throw Exception("API Error");
      }
    } on SocketException {
      throw Exception('Nessuna connessione a Internet o server 42 non raggiungibile.');
    } on http.ClientException {
      throw Exception('Nessuna connessione a Internet o server 42 non raggiungibile.');
    } catch (e, stackTrace) {
      debugPrint("🔵 [getUser] eccezione e:$e");
      debugPrint("🔵 [getUser] eccezione stackTrace:$stackTrace");
      rethrow;
    }
  }

  /// GET autenticata. Su 401 (token rifiutato prima della scadenza, es. revocato)
  /// rinnova il token e riprova una volta; se viene rifiutato ancora la sessione
  /// è finita (PROD) o le credenziali dell'app non sono valide (DEV).
  static Future<http.Response> _authorizedGet(Uri url) async {
    var response = await _get(url);
    if (response.statusCode == 401) {
      await StorageService.renewToken();
      response = await _get(url);
    }
    if (response.statusCode == 401) {
      if (AppConfig.isProd) {
        await StorageService.logout();
        throw const SessionExpiredException();
      }
      throw Exception("Invalid Token");
    }
    return response;
  }

  static Future<http.Response> _get(Uri url) {
    return http.get(
      url,
      headers: {
        'Authorization': 'Bearer ${StorageService.accessToken}',
        'Accept': 'application/json'
      }
    );
  }

  /// Revoca su 42 la sessione corrente e poi cancella i token locali.
  /// Il logout locale avviene comunque, anche se la revoca fallisce (es. offline).
  static Future<void> logout() async {
    // Revocando il refresh token 42 invalida anche l'access token collegato
    final String? token = StorageService.refreshToken ?? StorageService.accessToken;
    if (AppConfig.isProd && token != null) {
      try {
        final response = await http.post(
          Uri.parse('${AppConfig.apiUrl}/oauth/revoke'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'token': token,
            'client_id': AppConfig.uid,
            'client_secret': AppConfig.uidSecret,
          },
        );
        debugPrint("🔵 [logout] response oauth/revoke status Code ${response.statusCode}");
      } catch (e) {
        debugPrint("🟡 [logout] revoca del token non riuscita: $e");
      }
    }
    await StorageService.logout();
  }

  static Future<User> _buildUser(Map<String, dynamic> userData) async {
    final int userId = userData['id'];
    userData['projects_users'] = await _getAllProjectsRaw(userId);
    return User.fromJson(userData);
  }

  static Future<List<dynamic>> _getAllProjectsRaw(int userId) async {
    debugPrint("user id is: $userId");
    List<dynamic> allProjects = [];
    int pageNumber = 1;
    int pageSize = 100;
    bool keepFetching = true;

    while (keepFetching) {
      final url = Uri.parse(
        '${AppConfig.apiUrl}/v2/projects_users?filter[user_id]=$userId&page[size]=$pageSize&page[number]=$pageNumber',
      );

      try {
        debugPrint("🔵 Download pagina $pageNumber");
        final response = await _authorizedGet(url);
        debugPrint("🔵 [_getAllProjectsRaw] download progetti:$response");

        if (response.statusCode == 200) {
          List<dynamic> pageData = jsonDecode(response.body);
          debugPrint("🔵 [_getAllProjectsRaw] pageData:$pageData");
          if (pageData.isEmpty) {
            keepFetching = false;
          } else {
            allProjects.addAll(pageData);
            if (pageData.length < 30) {
              keepFetching = false;
            } else {
              pageNumber++;
            }
          }
        } else {
          keepFetching = false;
        }
      } on SocketException {
        throw const SocketException("Nessuna connessione a Internet o server 42 non raggiungibile.");
      } on SessionExpiredException {
        rethrow;
      } catch (e, stackTrace) {
        keepFetching = false;
        debugPrint("🔵 [_getAllProjectsRaw] eccezione e:$e");
        debugPrint("🔵 [_getAllProjectsRaw] eccezione stackTrace:$stackTrace");
      }
    }
    return allProjects;
  }
}