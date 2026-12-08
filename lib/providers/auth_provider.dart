
import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  String? _idToken;
  String? _email;
  String? _name;
  bool _isLoading = false;
  String _error = '';

  String? get idToken => _idToken;
  String? get email => _email;
  String? get name => _name;
  String get displayName => _name ?? _email ?? 'Account';
  bool get isLoading => _isLoading;
  String get error => _error;

  bool get isAuthenticated => _idToken != null;

  Future<void> signIn(String email, String password) async {
    _setLoading(true);

    try {
      final token = await _authService.signIn(email, password);
      _idToken = token;
      _email = email.trim();
      _name = _nameFromIdToken(token);
      _error = '';
    } catch (e) {
      _error = _cleanError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signUp(
    String email,
    String password, {
    required String name,
  }) async {
    _setLoading(true);

    try {
      await _authService.signUp(email, password, name: name);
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
    _name = null;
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

  String? _nameFromIdToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;

      final name = payload['name']?.toString().trim();
      if (name != null && name.isNotEmpty) return name;

      final givenName = payload['given_name']?.toString().trim() ?? '';
      final familyName = payload['family_name']?.toString().trim() ?? '';
      final combinedName = '$givenName $familyName'.trim();
      return combinedName.isEmpty ? null : combinedName;
    } catch (_) {
      return null;
    }
  }
}
