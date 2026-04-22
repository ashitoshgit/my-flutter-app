import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final _storage = LocalStorageService();

  AuthStatus _status = AuthStatus.initial;
  UserModel?  _user;
  String?     _error;

  AuthStatus get status => _status;
  UserModel? get currentUser => _user;
  String?    get errorMessage => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // ── Init (splash) ─────────────────────────────────────────────────────────
  Future<void> initialize() async {
    _status = AuthStatus.loading;
    notifyListeners();
    try {
      final user = await _storage.getCurrentUser();
      _user   = user;
      _status = user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    } catch (e) {
      debugPrint('Auth init: $e');
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ── Register ──────────────────────────────────────────────────────────────
  Future<bool> register({required String name, required String email, required String password}) async {
    _loading();
    try {
      final user = UserModel(
        id: const Uuid().v4(),
        name: name.trim(),
        email: email.trim().toLowerCase(),
        passwordHash: LocalStorageService.hashPassword(password),
        createdAt: DateTime.now(),
      );
      if (!await _storage.registerUser(user)) {
        _err('An account with this email already exists.');
        return false;
      }
      await _storage.saveCurrentUser(user);
      _user = user; _status = AuthStatus.authenticated; _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _err('Registration failed. Please try again.');
      return false;
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  Future<bool> login({required String email, required String password}) async {
    _loading();
    try {
      final user = await _storage.loginUser(email.trim().toLowerCase(), password);
      if (user == null) { _err('Invalid email or password.'); return false; }
      await _storage.saveCurrentUser(user);
      _user = user; _status = AuthStatus.authenticated; _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _err('Login failed. Please try again.');
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try { await _storage.clearCurrentUser(); } catch (_) {}
    _user = null; _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void _loading() { _status = AuthStatus.loading; _error = null; notifyListeners(); }
  void _err(String m) { _status = AuthStatus.unauthenticated; _error = m; notifyListeners(); }
  void clearError() { _error = null; notifyListeners(); }
}
