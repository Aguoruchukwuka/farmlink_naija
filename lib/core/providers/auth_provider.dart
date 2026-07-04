// lib/core/providers/auth_provider.dart

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../database/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  UserModel? get user => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Restore the active session (the user whose is_logged_in = 1) on app start.
  Future<void> loadCurrentUser() async {
    _currentUser = await _db.getCurrentUser();
    notifyListeners();
  }

  Future<bool> register({
    required String fullName,
    required String phoneNumber,
    required String state,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      // Check if phone already registered locally
      final existing = await _db.getUserByPhone(phoneNumber);
      if (existing != null) {
        _errorMessage = 'An account with this phone number already exists.';
        return false;
      }

      final user = UserModel(
        id:          const Uuid().v4(),
        fullName:    fullName,
        phoneNumber: phoneNumber,
        state:       state,
        role:        UserRole.farmer, // default; updated on profile setup screen
        createdAt:   DateTime.now(),
        passwordHash: password,
      );

      await _db.insertUser(user);
      await _db.setLoggedIn(user.id);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      debugPrint('AuthProvider.register error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String phoneNumber, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final user = await _db.getUserByPhone(phoneNumber);
      if (user == null) {
        _errorMessage = 'No account found with this phone number.';
        return false;
      }
      if (user.passwordHash != password) {
        _errorMessage = 'Incorrect password. Please try again.';
        return false;
      }
      await _db.setLoggedIn(user.id);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Login failed. Please try again.';
      debugPrint('AuthProvider.login error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile(UserModel updatedUser) async {
    _setLoading(true);
    try {
      await _db.updateUser(updatedUser);
      // Keep session marker on this user
      await _db.setLoggedIn(updatedUser.id);
      _currentUser = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update profile.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout the current user WITHOUT destroying their account record.
  /// The account stays in the DB so they can log back in later.
  Future<void> logout() async {
    final userId = _currentUser?.id;
    _currentUser = null;
    if (userId != null) {
      await _db.clearUserSession();
    }
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
