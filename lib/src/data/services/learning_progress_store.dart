import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LearningProgressEntry {
  const LearningProgressEntry({
    required this.userPhone,
    required this.courseId,
    required this.courseTitle,
    required this.creatorName,
    required this.lessonId,
    required this.lessonTitle,
    required this.mediaType,
    required this.pageNumber,
    required this.pageCount,
    required this.updatedAt,
  });

  final String userPhone;
  final int courseId;
  final String courseTitle;
  final String creatorName;
  final int lessonId;
  final String lessonTitle;
  final String mediaType;
  final int pageNumber;
  final int pageCount;
  final DateTime updatedAt;

  double get progressValue {
    if (pageCount <= 0) return 0;
    return (pageNumber / pageCount).clamp(0, 1).toDouble();
  }

  bool get isCompleted => pageCount > 0 && pageNumber >= pageCount;

  String get progressLabel {
    if (pageCount <= 0) return 'Started';
    return 'Page $pageNumber / $pageCount';
  }

  LearningProgressEntry copyWith({
    int? pageNumber,
    int? pageCount,
    DateTime? updatedAt,
  }) {
    return LearningProgressEntry(
      userPhone: userPhone,
      courseId: courseId,
      courseTitle: courseTitle,
      creatorName: creatorName,
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      mediaType: mediaType,
      pageNumber: pageNumber ?? this.pageNumber,
      pageCount: pageCount ?? this.pageCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_phone': userPhone,
      'course_id': courseId,
      'course_title': courseTitle,
      'creator_name': creatorName,
      'lesson_id': lessonId,
      'lesson_title': lessonTitle,
      'media_type': mediaType,
      'page_number': pageNumber,
      'page_count': pageCount,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory LearningProgressEntry.fromJson(Map<String, dynamic> json) {
    return LearningProgressEntry(
      userPhone: json['user_phone'] as String? ?? '',
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      courseTitle: json['course_title'] as String? ?? '',
      creatorName: json['creator_name'] as String? ?? '',
      lessonId: (json['lesson_id'] as num?)?.toInt() ?? 0,
      lessonTitle: json['lesson_title'] as String? ?? '',
      mediaType: json['media_type'] as String? ?? '',
      pageNumber: (json['page_number'] as num?)?.toInt() ?? 1,
      pageCount: (json['page_count'] as num?)?.toInt() ?? 1,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class LearningProgressStore {
  LearningProgressStore._();

  static final LearningProgressStore instance = LearningProgressStore._();
  ResumeTarget? _pendingResume;

  Future<List<LearningProgressEntry>> loadEntries(String userPhone) async {
    final entries = await _readAllEntries();
    final filtered = entries.where((entry) => entry.userPhone == userPhone).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  Future<LearningProgressEntry?> latestForCourse({
    required String userPhone,
    required int courseId,
  }) async {
    final entries = await loadEntries(userPhone);
    for (final entry in entries) {
      if (entry.courseId == courseId) {
        return entry;
      }
    }
    return null;
  }

  Future<void> savePdfProgress({
    required String userPhone,
    required int courseId,
    required String courseTitle,
    required String creatorName,
    required int lessonId,
    required String lessonTitle,
    required int pageNumber,
    required int pageCount,
  }) async {
    final entries = await _readAllEntries();
    final index = entries.indexWhere(
      (entry) =>
          entry.userPhone == userPhone &&
          entry.courseId == courseId &&
          entry.lessonId == lessonId,
    );
    final nextEntry = LearningProgressEntry(
      userPhone: userPhone,
      courseId: courseId,
      courseTitle: courseTitle,
      creatorName: creatorName,
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      mediaType: 'pdf',
      pageNumber: pageNumber,
      pageCount: pageCount,
      updatedAt: DateTime.now(),
    );
    if (index >= 0) {
      entries[index] = nextEntry;
    } else {
      entries.add(nextEntry);
    }
    await _writeAllEntries(entries);
  }

  void setPendingResume(LearningProgressEntry entry) {
    _pendingResume = ResumeTarget(
      userPhone: entry.userPhone,
      courseId: entry.courseId,
      lessonId: entry.lessonId,
      pageNumber: entry.pageNumber,
    );
  }

  ResumeTarget? consumePendingResume({
    required String userPhone,
    required int courseId,
  }) {
    final pending = _pendingResume;
    if (pending == null ||
        pending.userPhone != userPhone ||
        pending.courseId != courseId) {
      return null;
    }
    _pendingResume = null;
    return pending;
  }

  Future<List<LearningProgressEntry>> _readAllEntries() async {
    final file = await _storageFile();
    if (!await file.exists()) {
      return [];
    }
    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(LearningProgressEntry.fromJson)
        .toList();
  }

  Future<void> _writeAllEntries(List<LearningProgressEntry> entries) async {
    final file = await _storageFile();
    await file.writeAsString(
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<File> _storageFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/learning_progress.json');
  }
}

class ResumeTarget {
  const ResumeTarget({
    required this.userPhone,
    required this.courseId,
    required this.lessonId,
    required this.pageNumber,
  });

  final String userPhone;
  final int courseId;
  final int lessonId;
  final int pageNumber;
}
