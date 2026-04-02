import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  String? _userEmail;

  String? get userEmail => _userEmail;
  bool get isLoggedIn => _userEmail != null;

  /// Call once at app start to restore persisted session
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('user_email');
    notifyListeners();
  }

  /// Sign in with any non-empty email + password (no backend check)
  Future<String?> signIn(String email, String password) async {
    if (email.trim().isEmpty) return 'Please enter an email';
    if (password.length < 6) return 'Password must be at least 6 characters';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email.trim());
    _userEmail = email.trim();
    notifyListeners();
    return null; // null = success
  }

  /// Sign up with any non-empty email + password (no backend check)
  Future<String?> signUp(String email, String password) async {
    if (email.trim().isEmpty) return 'Please enter an email';
    if (password.length < 6) return 'Password must be at least 6 characters';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email.trim());
    _userEmail = email.trim();
    notifyListeners();
    return null; // null = success
  }

  /// Sign out and clear persisted session
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    _userEmail = null;
    notifyListeners();
  }
}
