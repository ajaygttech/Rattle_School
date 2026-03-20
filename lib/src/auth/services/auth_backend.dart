import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/config/backend_config.dart';

class OtpDispatchResult {
  const OtpDispatchResult({
    required this.message,
    this.debugOtp,
  });

  final String message;
  final String? debugOtp;
}

class AuthBackend {
  AuthBackend({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrls = baseUrl == null
            ? BackendConfig.candidateBaseUrls
            : <String>[baseUrl];

  final http.Client _client;
  final List<String> _baseUrls;

  Future<OtpDispatchResult> sendLoginOtp({
    required String phone,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final response = await _postJson(
      '/auth/mobile/send-login-otp',
      {'phone': normalizedPhone},
    );

    return _parseStatusResponse(response);
  }

  Future<AuthUser> verifyLoginOtp({
    required String phone,
    required String otp,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final response = await _postJson(
      '/auth/mobile/verify-login-otp',
      {
        'phone': normalizedPhone,
        'otp': otp.trim(),
      },
    );

    return _parseUserResponse(response);
  }

  Future<OtpDispatchResult> sendRegistrationOtp({
    required String name,
    required String phone,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final response = await _postJson(
      '/auth/mobile/send-otp',
      {
        'name': name.trim(),
        'phone': normalizedPhone,
      },
    );

    return _parseStatusResponse(response);
  }

  Future<AuthUser> verifyRegistrationOtp({
    required String name,
    required String phone,
    required String otp,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final response = await _postJson(
      '/auth/mobile/verify-otp',
      {
        'name': name.trim(),
        'phone': normalizedPhone,
        'otp': otp.trim(),
      },
    );

    return _parseUserResponse(response);
  }

  Future<AuthUser> signIn({
    required String identifier,
    required bool usePhone,
    required String password,
  }) async {
    final normalizedPhone = usePhone ? _normalizePhone(identifier) : '';
    final response = await _postJson(
      '/auth/login',
      {
        'email': usePhone ? '' : identifier.trim(),
        'phone': normalizedPhone,
        'password': password,
      },
    );

    return _parseUserResponse(response);
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final response = await _postJson(
      '/auth/register',
      {
        'name': name.trim(),
        'email': email.trim(),
        'phone': normalizedPhone,
        'password': password,
      },
    );

    return _parseUserResponse(response);
  }

  Future<void> signOut() async {}

  Future<AuthUser> fetchProfile({
    required String phone,
  }) async {
    final response = await _get('/auth/profile/${phone.trim()}');
    return _parseUserResponse(response);
  }

  Future<AuthUser> updateProfile({
    required AuthUser user,
  }) async {
    final response = await _putJson(
      '/auth/profile/${user.phone.trim()}',
      user.toJson(),
    );
    return _parseUserResponse(response);
  }

  Future<http.Response> _postJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _runRequest(
      (baseUrl) => _client.post(
        Uri.parse('$baseUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  Future<http.Response> _putJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _runRequest(
      (baseUrl) => _client.put(
        Uri.parse('$baseUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  Future<http.Response> _get(String path) {
    return _runRequest((baseUrl) => _client.get(Uri.parse('$baseUrl$path')));
  }

  Future<http.Response> _runRequest(
    Future<http.Response> Function(String baseUrl) request,
  ) async {
    final failures = <String>[];

    for (final baseUrl in _baseUrls) {
      try {
        return await request(baseUrl).timeout(const Duration(seconds: 10));
      } on http.ClientException catch (error) {
        failures.add('$baseUrl: ${error.message}');
      } on TimeoutException {
        failures.add('$baseUrl: timed out');
      } catch (error) {
        failures.add('$baseUrl: $error');
      }
    }

    final attempted = _baseUrls.join(', ');
    final details = failures.isEmpty ? attempted : failures.join(' | ');
    throw AuthException(
      'Network request failed. Tried: $details. ${BackendConfig.connectionHelp}',
    );
  }

  OtpDispatchResult _parseStatusResponse(http.Response response) {
    final data = _parseJsonMap(response.body);

    if (response.statusCode >= 400) {
      throw AuthException(
        data['message'] as String? ?? 'Request failed. Try again.',
      );
    }

    return OtpDispatchResult(
      message: data['message'] as String? ?? 'Request completed successfully.',
      debugOtp: data['debug_otp'] as String?,
    );
  }

  AuthUser _parseUserResponse(http.Response response) {
    final data = _parseJsonMap(response.body);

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
      address: user['address'] as String? ?? '',
      learnerLevel: user['learner_level'] as String? ?? '',
      currentTrack: user['current_track'] as String? ?? '',
      weeklyCommitment: user['weekly_commitment'] as String? ?? '',
      certificatesEarned: (user['certificates_earned'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> _parseJsonMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      throw const AuthException('Server returned an unreadable response.');
    }

    throw const AuthException('Invalid server response.');
  }

  String _normalizePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}
