import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rook_academy_ui/src/config/backend_config.dart';
import 'package:rook_academy_ui/src/data/models/announcement.dart';

class AnnouncementBackend {
  AnnouncementBackend({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrls = baseUrl == null
            ? BackendConfig.candidateBaseUrls
            : <String>[baseUrl];

  final http.Client _client;
  final List<String> _baseUrls;

  String resolveImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final baseUrl = _baseUrls.first;
    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }
    return '$baseUrl/$path';
  }

  Future<List<Announcement>> getAnnouncements() async {
    final response = await _runRequest(
      (baseUrl) => _client.get(Uri.parse('$baseUrl/api/announcements')),
    );

    if (response.statusCode >= 400) {
      throw AnnouncementBackendException(
        'Failed to load announcements (${response.statusCode}).',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['announcements'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return items.map(Announcement.fromJson).toList();
  }

  Future<http.Response> _runRequest(
    Future<http.Response> Function(String baseUrl) request,
  ) async {
    Object? lastError;
    for (final baseUrl in _baseUrls) {
      try {
        return await request(baseUrl).timeout(const Duration(seconds: 10));
      } catch (error) {
        lastError = error;
      }
    }

    throw AnnouncementBackendException(
      'Failed to connect to backend. ${lastError ?? ''}'.trim(),
    );
  }
}

class AnnouncementBackendException implements Exception {
  const AnnouncementBackendException(this.message);

  final String message;

  @override
  String toString() => message;
}
