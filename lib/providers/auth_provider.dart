import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/user_model.dart';

/// Provider untuk manajemen state autentikasi.
/// Menggunakan SharedPreferences untuk persist sesi login.
class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // ── Getters ──────────────────────────────────────────────────────
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ── Init: cek sesi yang tersimpan ────────────────────────────────
  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString('logged_username');
    final savedDisplay = prefs.getString('logged_displayname');

    if (savedUsername != null && savedDisplay != null) {
      _currentUser = User(
        username: savedUsername,
        displayName: savedDisplay,
      );
      notifyListeners();
    }
  }

  // ── Login ─────────────────────────────────────────────────────────
  /// Memvalidasi kredensial dan menyimpan sesi ke SharedPreferences.
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulasi delay jaringan agar terasa natural
    await Future.delayed(const Duration(milliseconds: 600));

    final user = AuthCredentials.validate(username.trim(), password);

    if (user != null) {
      _currentUser = user;

      // Simpan sesi
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('logged_username', user.username);
      await prefs.setString('logged_displayname', user.displayName);

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Username atau password salah.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_username');
    await prefs.remove('logged_displayname');

    _currentUser = null;
    notifyListeners();
  }
}
