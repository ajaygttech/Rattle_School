import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';

class AuthSessionStore {
  AuthSessionStore._();

  static final AuthSessionStore instance = AuthSessionStore._();

  Future<AuthUser?> loadUser() async {
    final file = await _sessionFile();
    if (!await file.exists()) {
      return null;
    }

    final raw = await file.readAsString();
    if (raw.trim().isEmpty) {
      return null;
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;
    return AuthUser.fromJson(data);
  }

  Future<void> saveUser(AuthUser user) async {
    final file = await _sessionFile();
    await file.writeAsString(jsonEncode(user.toJson()));
  }

  Future<void> clear() async {
    final file = await _sessionFile();
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<File> _sessionFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/auth_session.json');
  }
}
