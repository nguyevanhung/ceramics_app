import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../utils/logger.dart';

/// Login Provider - Manages authentication state
class LoginProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  String? _error;
  LoginResponse? _loginResponse;
  bool _isAuthenticated = false;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  LoginResponse? get loginResponse => _loginResponse;
  bool get isAuthenticated => _isAuthenticated;

  /// Auto-login with hardcoded credentials
  Future<bool> autoLogin({
    String phoneNumber = '0901234567',
    String password = '123456',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        phoneNumber: phoneNumber,
        password: password,
        rememberMe: true,
      );

      if (response.isSuccess && response.data != null) {
        _loginResponse = response.data;
        _isAuthenticated = true;
        AppLogger.success(
          'Auto-login successful! User: ${response.data?.userId}',
        );
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message ?? 'Login failed';
        AppLogger.error('Auto-login failed: ${_error}');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('Exception during auto-login: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Manual login
  Future<bool> login({
    required String phoneNumber,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        phoneNumber: phoneNumber,
        password: password,
        rememberMe: true,
      );

      if (response.isSuccess && response.data != null) {
        _loginResponse = response.data;
        _isAuthenticated = true;
        AppLogger.success('Login successful!');
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message ?? 'Login failed';
        AppLogger.error('Login failed: ${_error}');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('Exception during login: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<bool> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.logout();

      if (response.isSuccess) {
        _loginResponse = null;
        _isAuthenticated = false;
        AppLogger.success('Logout successful!');
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message ?? 'Logout failed';
        AppLogger.error('Logout failed: ${_error}');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('Exception during logout: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
