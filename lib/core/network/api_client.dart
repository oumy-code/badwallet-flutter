import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';

/// Petit wrapper autour de `package:http` qui :
/// - ajoute les en-têtes JSON,
/// - applique un timeout,
/// - transforme les erreurs HTTP/réseau en [ApiException] lisibles,
/// - décode automatiquement le corps JSON.
class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<dynamic> get(String url) async {
    return _send(() => _client
        .get(Uri.parse(url), headers: _jsonHeaders)
        .timeout(ApiConstants.timeout));
  }

  Future<dynamic> post(String url, {Object? body}) async {
    return _send(() => _client
        .post(
          Uri.parse(url),
          headers: _jsonHeaders,
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(ApiConstants.timeout));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response res;
    try {
      res = await request();
    } on TimeoutException {
      throw ApiException(
          'Le serveur ne répond pas. Vérifiez que la BadWallet API est démarrée '
          'sur ${ApiConstants.baseUrl}.');
    } catch (_) {
      throw ApiException(
          'Impossible de joindre le serveur (${ApiConstants.baseUrl}). '
          'Backend démarré ? Bonne adresse (10.0.2.2 sur émulateur) ?');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      try {
        return jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        // Réponse non-JSON (ex. un simple texte) : on renvoie la chaîne brute.
        return utf8.decode(res.bodyBytes);
      }
    }

    throw ApiException.fromStatus(res.statusCode, res.body);
  }

  void close() => _client.close();
}
