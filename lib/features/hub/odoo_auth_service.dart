import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Odoo is the single authentication and registration authority for the app.
/// This service stores only the Odoo session cookie, never a user password.
class OdooAuthService {
  OdooAuthService({
    http.Client? client,
    FlutterSecureStorage? storage,
    String baseUrl = 'https://hub.noorazar.af',
    String database = const String.fromEnvironment('ODOO_DB'),
  })  : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage(),
        _baseUrl = baseUrl,
        _database = database;

  static const _sessionKey = 'ODOO_SESSION_ID';
  final http.Client _client;
  final FlutterSecureStorage _storage;
  final String _baseUrl;
  final String _database;

  String? _sessionId;
  int? _uid;

  bool get isAuthenticated => _sessionId != null && _uid != null;
  int? get userId => _uid;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_sessionId != null) 'Cookie': 'session_id=$_sessionId',
      };

  Future<Map<String, dynamic>> _rpc(
    String path,
    Map<String, dynamic> params, {
    bool authenticated = false,
  }) async {
    if (authenticated && !isAuthenticated) {
      throw const OdooAuthException('Your session has expired. Please sign in again.');
    }
    final response = await _client
        .post(
          Uri.parse('$_baseUrl$path'),
          headers: _headers,
          body: jsonEncode({
            'jsonrpc': '2.0',
            'method': 'call',
            'params': params,
          }),
        )
        .timeout(const Duration(seconds: 25));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const OdooAuthException('The server could not complete the request.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const OdooAuthException('The server returned an invalid response.');
    }
    if (decoded['error'] != null) {
      final error = decoded['error'];
      final data = error is Map ? error['data'] : null;
      final message = data is Map
          ? data['message']
          : (error is Map ? error['message'] : null);
      throw OdooAuthException(
        message is String && message.isNotEmpty
            ? message
            : 'The request could not be completed.',
      );
    }
    final result = decoded['result'];
    if (result is! Map<String, dynamic>) {
      throw const OdooAuthException('The server returned an invalid response.');
    }
    return result;
  }

  Future<void> signIn({
    required String login,
    required String password,
  }) async {
    if (_database.isEmpty) {
      throw const OdooAuthException('The app is missing its Odoo database configuration.');
    }
    _sessionId = null;
    _uid = null;
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/web/session/authenticate'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'jsonrpc': '2.0',
            'method': 'call',
            'params': {
              'db': _database,
              'login': login.trim(),
              'password': password,
            },
          }),
        )
        .timeout(const Duration(seconds: 25));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const OdooAuthException('The server could not complete sign in.');
    }
    final decoded = jsonDecode(response.body);
    final result = decoded is Map<String, dynamic> ? decoded['result'] : null;
    final uid = result is Map ? result['uid'] : null;
    final cookie = RegExp(r'session_id=([^;]+)')
        .firstMatch(response.headers['set-cookie'] ?? '')
        ?.group(1);
    if (uid is! int || uid <= 0 || cookie == null || cookie.isEmpty) {
      throw const OdooAuthException('Sign in failed. Check your email and password.');
    }
    _uid = uid;
    _sessionId = cookie;
    await _storage.write(key: _sessionKey, value: cookie);
  }

  Future<void> restoreSession() async {
    final saved = await _storage.read(key: _sessionKey);
    if (saved == null || saved.isEmpty) return;
    _sessionId = saved;
    try {
      final info = await _rpc('/web/session/get_session_info', const {},
          authenticated: true);
      final uid = info['uid'];
      if (uid is int && uid > 0) {
        _uid = uid;
        return;
      }
    } catch (_) {
      // A stale or invalid cookie is cleared below.
    }
    await clearSession();
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> values) async {
    // The candidate backend contract is documented in backend_candidate/.
    // Registration does not create an authenticated app session.
    return _rpc('/api/v1/auth/signup', values);
  }

  Future<void> signOut() async {
    if (isAuthenticated) {
      try {
        await _rpc('/web/session/destroy', const {}, authenticated: true);
      } catch (_) {
        // Local credentials must still be cleared if the remote session expired.
      }
    }
    await clearSession();
  }

  Future<void> clearSession() async {
    _sessionId = null;
    _uid = null;
    await _storage.delete(key: _sessionKey);
  }
}

class OdooAuthException implements Exception {
  const OdooAuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
