import 'package:flutter/material.dart';
import 'package:package_tracker/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  String? _userEmail;
  bool _isLoading = false;
  String? _errorMessage;

  String? get userEmail => _userEmail;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _userEmail != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    // Listen to auth state changes
    AuthService.authStateChanges.listen((String? email) {
      _userEmail = email;
      notifyListeners();
    });
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Sign in with email and password
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final result = await AuthService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result != null) {
        _userEmail = result['user']['email'];
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Create user with email and password
  Future<bool> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final result = await AuthService.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result != null) {
        _userEmail = result['user']['email'];
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _setError(null);

      await AuthService.signOut();
      _userEmail = null;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _setError(null);

      await AuthService.resetPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Check if user is logged in on app start
  Future<void> checkAuthState() async {
    try {
      _setLoading(true);

      final isLoggedIn = await AuthService.getSavedLoginState();
      if (isLoggedIn && AuthService.currentUser != null) {
        _user = AuthService.currentUser;
      } else {
        _user = null;
      }

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }
}
