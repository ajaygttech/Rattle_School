import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rook_academy_ui/src/config/backend_config.dart';
import 'package:rook_academy_ui/src/data/models/course.dart';

class CourseBackend {
  CourseBackend({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? BackendConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  String resolveImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (path.startsWith('/')) {
      return '$_baseUrl$path';
    }
    return '$_baseUrl/$path';
  }

  Future<List<Course>> getCourses() async {
    final response = await _client.get(Uri.parse('$_baseUrl/api/courses'));
    if (response.statusCode >= 400) {
      throw CourseBackendException(
        'Failed to load courses (${response.statusCode}) from $_baseUrl.',
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['courses'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return items.map(Course.fromJson).toList();
  }

  Future<Course> getCourse(int courseId) async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/api/courses/$courseId'));
    if (response.statusCode >= 400) {
      throw CourseBackendException(
        'Course not found (${response.statusCode}) from $_baseUrl.',
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final course = data['course'] as Map<String, dynamic>? ?? {};
    return Course.fromJson(course);
  }

  Future<List<Lesson>> getLessons(int courseId) async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/api/courses/$courseId/lessons'));
    if (response.statusCode >= 400) {
      throw CourseBackendException(
        'Lessons not found (${response.statusCode}) from $_baseUrl.',
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['lessons'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return items.map(Lesson.fromJson).toList();
  }
}

class CourseBackendException implements Exception {
  const CourseBackendException(this.message);

  final String message;
}
