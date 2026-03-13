import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';

class AuthBackend {
  AuthBackend({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? _defaultBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // With `adb reverse tcp:5000 tcp:5000`, Android can hit the local Flask server.
        return 'http://127.0.0.1:5000';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return 'http://127.0.0.1:5000';
      case TargetPlatform.fuchsia:
        return 'http://127.0.0.1:5000';
    }
  }

  Future<AuthUser> signIn({
    required String identifier,
    required bool usePhone,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': usePhone ? '' : identifier.trim(),
        'phone': usePhone ? identifier.trim() : '',
        'password': password,
      }),
    );

    return _parseUserResponse(response);
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
      }),
    );

    return _parseUserResponse(response);
  }

  Future<void> signOut() async {}

  AuthUser _parseUserResponse(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      throw AuthException(
        data['message'] as String? ?? 'Request failed. Try again.',
      );
    }

    final user = data['user'] as Map<String, dynamic>?;
    if (user == null) {
      throw const AuthException('Invalid server response.');
    }

    return AuthUser(
      name: user['name'] as String? ?? '',
      email: user['email'] as String? ?? '',
      phone: user['phone'] as String? ?? '',
    );
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}
