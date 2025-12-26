import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _userKey = 'user_logged_in';
  static const String _userEmailKey = 'user_email';
  static const String _userPasswordKey = 'user_password';

  // Simple user model for local auth
  static String? _currentUserEmail;
  static bool _isLoggedIn = false;

  // Get current user email
  static String? get currentUserEmail => _currentUserEmail;

  // Check if user is logged in
  static bool get isLoggedIn => _isLoggedIn;

  // Auth state changes stream (simplified)
  static Stream<String?> get authStateChanges async* {
    yield _currentUserEmail;
  }

  // Sign in with email and password
  static Future<Map<String, dynamic>?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString(_userEmailKey);
      final savedPassword = prefs.getString(_userPasswordKey);

      if (savedEmail == email && savedPassword == password) {
        _currentUserEmail = email;
        _isLoggedIn = true;
        await _saveLoginState(true, email);
        return {
          'user': {'email': email}
        };
      } else {
        throw 'Invalid email or password. Please try again.';
      }
    } catch (e) {
      throw e.toString();
    }
  }

  // Create user with email and password
  static Future<Map<String, dynamic>?> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString(_userEmailKey);

      if (savedEmail == email) {
        throw 'An account already exists with this email address.';
      }

      // Save user credentials
      await prefs.setString(_userEmailKey, email);
      await prefs.setString(_userPasswordKey, password);

      _currentUserEmail = email;
      _isLoggedIn = true;
      await _saveLoginState(true, email);

      return {
        'user': {'email': email}
      };
    } catch (e) {
      throw e.toString();
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      _currentUserEmail = null;
      _isLoggedIn = false;
      await _saveLoginState(false, null);
    } catch (e) {
      throw 'Failed to sign out. Please try again.';
    }
  }

  // Reset password (simplified - just show success message)
  static Future<void> resetPassword(String email) async {
    try {
      // In a real app, you would send an email here
      // For demo purposes, we'll just simulate success
      await Future.delayed(const Duration(seconds: 1));
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Save login state to SharedPreferences
  static Future<void> _saveLoginState(bool isLoggedIn, String? email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userKey, isLoggedIn);
    if (email != null) {
      await prefs.setString(_userEmailKey, email);
    }
  }

  // Get saved login state
  static Future<bool> getSavedLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_userKey) ?? false;
    if (isLoggedIn) {
      _currentUserEmail = prefs.getString(_userEmailKey);
      _isLoggedIn = true;
    }
    return isLoggedIn;
  }
}
