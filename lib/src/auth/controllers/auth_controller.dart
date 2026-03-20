import 'package:flutter/foundation.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/auth/services/auth_backend.dart';
import 'package:rook_academy_ui/src/auth/services/auth_session_store.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._backend);

  final AuthBackend _backend;
  final AuthSessionStore _sessionStore = AuthSessionStore.instance;

  AuthUser? _user;
  bool _isBusy = false;
  String? _errorMessage;
  String? _statusMessage;
  bool _isRestoring = true;

  AuthUser? get user => _user;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  String? get statusMessage => _statusMessage;
  bool get isAuthenticated => _user != null;
  bool get isRestoring => _isRestoring;

  Future<void> restoreSession() async {
    _isRestoring = true;
    notifyListeners();

    try {
      _user = await _sessionStore.loadUser();
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<OtpDispatchResult?> sendLoginOtp({
    required String phone,
  }) async {
    return _runAuthAction(() async {
      return _backend.sendLoginOtp(phone: phone);
    });
  }

  Future<bool> verifyLoginOtp({
    required String phone,
    required String otp,
  }) async {
    final result = await _runAuthAction<bool>(() async {
      _user = await _backend.verifyLoginOtp(
        phone: phone,
        otp: otp,
      );
      return true;
    });
    return result ?? false;
  }

  Future<OtpDispatchResult?> sendRegistrationOtp({
    required String name,
    required String phone,
  }) async {
    return _runAuthAction(() async {
      return _backend.sendRegistrationOtp(name: name, phone: phone);
    });
  }

  Future<bool> verifyRegistrationOtp({
    required String name,
    required String phone,
    required String otp,
  }) async {
    final result = await _runAuthAction<bool>(() async {
      _user = await _backend.verifyRegistrationOtp(
        name: name,
        phone: phone,
        otp: otp,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> signIn({
    required String identifier,
    required bool usePhone,
    required String password,
  }) async {
    final result = await _runAuthAction<bool>(() async {
      _user = await _backend.signIn(
        identifier: identifier,
        usePhone: usePhone,
        password: password,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final result = await _runAuthAction<bool>(() async {
      _user = await _backend.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    });
    return result ?? false;
  }

  Future<void> signOut() async {
    _isBusy = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();

    try {
      await _backend.signOut();
      _user = null;
      await _sessionStore.clear();
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    _errorMessage = 'Google sign-in is not configured yet.';
    notifyListeners();
  }

  Future<bool> refreshProfile() async {
    if (_user == null) return false;
    final result = await _runAuthAction<bool>(() async {
      _user = await _backend.fetchProfile(phone: _user!.phone);
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateProfile(AuthUser updatedUser) async {
    final result = await _runAuthAction<bool>(() async {
      _user = await _backend.updateProfile(user: updatedUser);
      return true;
    });
    return result ?? false;
  }

  Future<T?> _runAuthAction<T>(Future<T> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();

    try {
      final result = await action();
      if (result is OtpDispatchResult) {
        _statusMessage = result.message;
      }
      if (_user != null) {
        await _sessionStore.saveUser(_user!);
      }
      return result;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
