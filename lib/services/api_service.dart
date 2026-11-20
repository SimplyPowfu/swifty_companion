import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:swifty_companion/models/user.dart';
import '../config/app_config.dart';
import '../services/storage_service.dart';

abstract class ApiService{
  static Future <void> autenticate() async {
    final refresh = StorageService.isTokenExpired;
    final url = Uri.parse('${AppConfig.apiUrl}/oauth/${AppConfig.isProd && !refresh ? 'authorize' : 'token'}');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: _buildBody(refresh),
      );
      debugPrint("🔵 [autenticate] response oauth/token ${response.body}. status Code ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final isSaved = await StorageService.saveTokens(data);
        if (!isSaved) {
          throw Exception('Errore durante il salvataggio dei token nello storage.');
        }
      } else {
        throw Exception('Autenticazione fallita (${response.statusCode}): ${response.body}');
      }
    } on SocketException {
      throw Exception('Nessuna connessione a Internet o server 42 non raggiungibile.');
    } catch (e, stackTrace) {
      debugPrint("🔵 [autenticate] eccezione e:$e");
      debugPrint("🔵 [autenticate] eccezione stackTrace:$stackTrace");
      rethrow;
    }
  }

  static Future <void> authorize() async {
    //implementare login tramite account 42
  }

  static Object _buildBody(bool refresh) {
    Object body;
    if (refresh && AppConfig.isProd) {
      body = {
        'grant_type': 'refresh_token',
        'client_id': AppConfig.uid,
        'client_secret': AppConfig.uidSecret,
        "refresh_token": StorageService.refreshToken
      };
    }
    else {
      body = {
        'grant_type': 'client_credentials',
        'client_id': AppConfig.uid,
        'client_secret': AppConfig.uidSecret,
      };
    }
    return body;
  }

  static Future <User?> getUser([String? name]) async {
    await StorageService.hasValidToken();
    final url = Uri.parse('${AppConfig.apiUrl}/v2/${name == null ? 'me' : 'users/$name' }');
    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${StorageService.accessToken}',
          'Accept': 'application/json'
        }
      );
      debugPrint("🔵 [getUser] response /v2/users/$name ${response.body}. status Code ${response.statusCode}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return await _buildUser(data, StorageService.accessToken!);
      } else if (response.statusCode == 401) {
        throw Exception("Invalid Token");
      } else if (response.statusCode == 404) {
        throw Exception("User not found");
      }else {
        throw Exception("API Error");
      }
    } on SocketException {
      throw Exception('Nessuna connessione a Internet o server 42 non raggiungibile.');
    } catch (e, stackTrace) {
      debugPrint("🔵 [getUser] eccezione e:$e");
      debugPrint("🔵 [getUser] eccezione stackTrace:$stackTrace");
      rethrow;
    }
  }

  static Future<User> _buildUser(
    Map<String, dynamic> userData,
    String token,
  ) async {
    final int userId = userData['id'];
    userData['projects_users'] = await _getAllProjectsRaw(userId, token);
    return User.fromJson(userData);
  }

  static Future<List<dynamic>> _getAllProjectsRaw(int userId, String token) async {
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
        final response = await http.get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json'
          }
        );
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
      } catch (e, stackTrace) {
        keepFetching = false;
        debugPrint("🔵 [_getAllProjectsRaw] eccezione e:$e");
        debugPrint("🔵 [_getAllProjectsRaw] eccezione stackTrace:$stackTrace");
      }
    }
    return allProjects;
  }
}