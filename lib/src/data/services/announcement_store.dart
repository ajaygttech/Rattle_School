import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class AnnouncementState {
  const AnnouncementState({
    this.seenIds = const <int>{},
    this.dismissedIds = const <int>{},
  });

  final Set<int> seenIds;
  final Set<int> dismissedIds;

  AnnouncementState copyWith({
    Set<int>? seenIds,
    Set<int>? dismissedIds,
  }) {
    return AnnouncementState(
      seenIds: seenIds ?? this.seenIds,
      dismissedIds: dismissedIds ?? this.dismissedIds,
    );
  }
}

class AnnouncementStore {
  AnnouncementStore._();

  static final AnnouncementStore instance = AnnouncementStore._();

  Future<AnnouncementState> load(String userKey) async {
    final file = await _fileFor(userKey);
    if (!await file.exists()) {
      return const AnnouncementState();
    }

    final raw = await file.readAsString();
    if (raw.trim().isEmpty) {
      return const AnnouncementState();
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;
    return AnnouncementState(
      seenIds: _toIntSet(data['seen_ids']),
      dismissedIds: _toIntSet(data['dismissed_ids']),
    );
  }

  Future<void> save(String userKey, AnnouncementState state) async {
    final file = await _fileFor(userKey);
    await file.writeAsString(
      jsonEncode({
        'seen_ids': state.seenIds.toList()..sort(),
        'dismissed_ids': state.dismissedIds.toList()..sort(),
      }),
    );
  }

  Future<File> _fileFor(String userKey) async {
    final directory = await getApplicationDocumentsDirectory();
    final safeUserKey = userKey.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File('${directory.path}/announcement_state_$safeUserKey.json');
  }

  Set<int> _toIntSet(Object? value) {
    final list = value as List<dynamic>? ?? const <dynamic>[];
    return list.map((item) => (item as num).toInt()).toSet();
  }
}
