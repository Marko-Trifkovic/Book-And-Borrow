import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _api;
  final String requiredRole;
  final String wrongRoleMessage;

  User? _user;
  String? _sessionMessage;

  AuthProvider(this._api, {required this.requiredRole, required this.wrongRoleMessage}) {
    _api.onUnauthorized = () => _clearSession('Sesija je istekla. Prijavite se ponovo.');
  }

  User? get user => _user;

  bool get isLoggedIn => _user != null;

  String? get sessionMessage => _sessionMessage;

  Future<void> login(String username, String password) async =>
      _startSession(await _api.post('auth/login', {'username': username, 'password': password}));

  Future<void> register(Map<String, Object?> request) async => _startSession(await _api.post('auth/register', request));

  Future<User> updateProfile(Map<String, Object?> request) async {
    _user = User.fromJson(await _api.put('users/me', request));
    notifyListeners();

    return _user!;
  }

  Future<void> changePassword(Map<String, Object?> request) => _api.post('auth/change-password', request);

  Future<void> forgotPassword(String email) => _api.post('auth/forgot-password', {'email': email});

  Future<void> resetPassword(Map<String, Object?> request) => _api.post('auth/reset-password', request);

  Future<void> _startSession(Map<String, dynamic> json) async {
    final LoginResponse response = LoginResponse.fromJson(json);
    _api.token = response.token;

    if (!response.user.roles.contains(requiredRole)) {
      await logout();
      throw ApiException(wrongRoleMessage);
    }

    _user = response.user;
    _sessionMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _api.post('auth/logout');
    } on ApiException catch (exception) {
      debugPrint('Odjava na serveru nije uspjela: $exception');
    }
    _clearSession(null);
  }

  void _clearSession(String? message) {
    _api.token = null;
    _user = null;
    _sessionMessage = message;
    notifyListeners();
  }
}
