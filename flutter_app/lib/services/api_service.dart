import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/user_profile.dart';

/// Any error from the backend (or the network) with a user-friendly message.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);

  /// Token missing/expired - the user must log in again.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Talks to the PHP backend and keeps the auth token in shared_preferences.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const _tokenKey = 'auth_token';

  final http.Client _client = http.Client();
  String? _token;

  bool get hasToken => _token != null && _token!.isNotEmpty;

  /// Load the saved token (call once at startup).
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ------------------------------------------------------------------ API

  Future<UserProfile> register({
    required String username,
    required String password,
    String? email,
    String? avatar,
  }) async {
    final data = await _post('/api/register.php', {
      'username': username,
      'email': email ?? '',
      'password': password,
      'avatar': ?avatar,
    }, auth: false);
    await _saveToken(data['token'] as String);
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Choose a Coda Crew character (key from Crew.all).
  Future<UserProfile> setAvatar(String avatar) async {
    final data = await _post('/api/avatar.php', {'avatar': avatar});
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserProfile> login({
    required String username,
    required String password,
  }) async {
    final data = await _post('/api/login.php', {
      'username': username,
      'password': password,
    }, auth: false);
    await _saveToken(data['token'] as String);
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Live profile straight from the DB (admin edits appear here).
  Future<UserProfile> profile() async {
    final data = await _send(
      () =>
          _client.get(_uri('/api/profile.php'), headers: _headers(auth: true)),
    );
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<GameResult> gameResult({required bool won, required int stake}) async {
    final data = await _post('/api/game_result.php', {
      'won': won,
      'stake': stake,
    });
    final r = data['result'] as Map<String, dynamic>;
    return GameResult(
      won: r['won'] == true,
      coinChange: (r['coin_change'] as num).toInt(),
      xpGained: (r['xp_gained'] as num).toInt(),
      leveledUp: r['leveled_up'] == true,
      user: UserProfile.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  // ------------------------------------------------------------------ plumbing

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Map<String, String> _headers({required bool auth}) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (auth && hasToken) 'Authorization': 'Bearer $_token',
  };

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) {
    return _send(
      () => _client.post(
        _uri(path),
        headers: _headers(auth: auth),
        body: jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    http.Response res;
    try {
      res = await request().timeout(AppConfig.requestTimeout);
    } on TimeoutException {
      throw const ApiException('The server took too long to answer.');
    } on SocketException {
      throw const ApiException(
        'Cannot reach the server. Check AppConfig.apiBaseUrl and that XAMPP is running.',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    }

    Map<String, dynamic> data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'Unexpected server response (HTTP ${res.statusCode}).',
        res.statusCode,
      );
    }

    if (res.statusCode >= 400 || data['ok'] != true) {
      if (res.statusCode == 401) {
        await logout();
      }
      throw ApiException(
        '${data['error'] ?? 'Request failed'}',
        res.statusCode,
      );
    }
    return data;
  }
}
