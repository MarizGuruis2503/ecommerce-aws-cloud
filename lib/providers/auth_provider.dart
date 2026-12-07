
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  String? _idToken;
  String? _email;
  bool _isLoading = false;
  String _error = '';

  String? get idToken => _idToken;
  String? get email => _email;
  bool get isLoading => _isLoading;
  String get error => _error;

  bool get isAuthenticated => _idToken != null;

  Future<void> signIn(String email, String password) async {
    _setLoading(true);

    try {
      _idToken = await _authService.signIn(email, password);
      _email = email.trim();
      _error = '';
    } catch (e) {
      _error = _cleanError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signUp(String email, String password) async {
    _setLoading(true);

    try {
      await _authService.signUp(email, password);
      _error = '';
    } catch (e) {
      _error = _cleanError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> confirmSignUp(
    String email,
    String confirmationCode,
  ) async {
    _setLoading(true);

    try {
      await _authService.confirmSignUp(email, confirmationCode);
      _error = '';
    } catch (e) {
      _error = _cleanError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resendConfirmationCode(String email) async {
    _setLoading(true);

    try {
      await _authService.resendConfirmationCode(email);
      _error = '';
    } catch (e) {
      _error = _cleanError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void signOut() {
    _idToken = null;
    _email = null;
    _error = '';
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
