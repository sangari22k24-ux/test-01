import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> restoreSession() async {
    try {
      final userId = await PreferencesService.instance.getCurrentUserId();
      if (userId != null) {
        _currentUser = await DatabaseService.instance.findUserById(userId);
        if (_currentUser == null) {
          await PreferencesService.instance.setCurrentUserId(null);
        }
      }
    } catch (_) {
      _currentUser = null;
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final normalizedEmail = email.trim().toLowerCase();
      final existing =
          await DatabaseService.instance.findUserByEmail(normalizedEmail);
      if (existing != null) {
        _errorMessage =
            'An account with this email already exists. Please log in instead.';
        return false;
      }

      final salt = AuthService.generateSalt();
      final hash = AuthService.hashPassword(password, salt);
      final user = UserModel(
        name: name.trim(),
        email: normalizedEmail,
        passwordHash: hash,
        passwordSalt: salt,
        createdAt: DateTime.now(),
      );

      final saved = await DatabaseService.instance.insertUser(user);
      _currentUser = saved;
      await PreferencesService.instance.setCurrentUserId(saved.id);
      return true;
    } catch (e) {
      _errorMessage = 'Could not create your account. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final normalizedEmail = email.trim().toLowerCase();
      final user =
          await DatabaseService.instance.findUserByEmail(normalizedEmail);
      if (user == null) {
        _errorMessage = 'No account found for this email. Please sign up first.';
        return false;
      }

      final isValid = AuthService.verifyPassword(
        password: password,
        salt: user.passwordSalt,
        expectedHash: user.passwordHash,
      );
      if (!isValid) {
        _errorMessage = 'Incorrect password. Please try again.';
        return false;
      }

      _currentUser = user;
      await PreferencesService.instance.setCurrentUserId(user.id);
      return true;
    } catch (e) {
      _errorMessage = 'Unable to sign in right now. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await PreferencesService.instance.setCurrentUserId(null);
    notifyListeners();
  }
}
