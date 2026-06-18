import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_lite/services/auth_service.dart';

enum AuthStatus { idle, loading, success, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus status = AuthStatus.idle;
  String? errorMessage;
  String? accessToken;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic>? currentUser;

  Future<void> login(String identifier, String password) async {
    status = AuthStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      final data = await _authService.login(identifier, password);
      final newToken = data['data']['accessToken'];
      if (newToken == null) throw Exception('Missing access token');
      accessToken = newToken;
      final refreshToken = data['data']['refreshToken'];
      final prefs = await SharedPreferences.getInstance();
      if (accessToken != null) {
        await prefs.setString('accessToken', accessToken!);
      }
      await prefs.setString('refreshToken', refreshToken);

      status = AuthStatus.success;
      currentUser = data['data']['user'];
      accessToken = newToken;
      _isLoggedIn = true;
    } catch (e) {
      status = AuthStatus.error;
      errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    if (token != null && token.isNotEmpty) {
      accessToken = token;
      _isLoggedIn = true;
      currentUser = await AuthService().getCurrentUser(token);
    } else {
      _isLoggedIn = false;
    }
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("accessToken");
    await prefs.remove("refreshToken");

    accessToken = null;
    _isLoggedIn = false;
    status = AuthStatus.idle;

    notifyListeners();
  }
}
