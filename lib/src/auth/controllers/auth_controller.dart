import 'package:flutter/foundation.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/auth/services/auth_backend.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._backend);

  final AuthBackend _backend;

  AuthUser? _user;
  bool _isBusy = false;
  String? _errorMessage;

  AuthUser? get user => _user;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  Future<bool> signIn({
    required String identifier,
    required bool usePhone,
    required String password,
  }) async {
    return _runAuthAction(() async {
      _user = await _backend.signIn(
        identifier: identifier,
        usePhone: usePhone,
        password: password,
      );
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    return _runAuthAction(() async {
      _user = await _backend.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
    });
  }

  Future<void> signOut() async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _backend.signOut();
      _user = null;
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
