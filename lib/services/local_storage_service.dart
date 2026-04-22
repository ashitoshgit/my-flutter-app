import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/book_model.dart';

class LocalStorageService {
  static const _usersKey       = 'lms_users';
  static const _booksKey       = 'lms_books';
  static const _currentUserKey = 'lms_current_user';

  // ── Password hashing ──────────────────────────────────────────────────────
  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  // ── Users ─────────────────────────────────────────────────────────────────
  Future<List<UserModel>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
  }

  Future<bool> registerUser(UserModel user) async {
    final users = await _getUsers();
    final exists = users.any((u) => u.email == user.email.toLowerCase());
    if (exists) return false;
    users.add(user);
    await _saveUsers(users);
    return true;
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final users = await _getUsers();
    final hash = hashPassword(password);
    try {
      return users.firstWhere(
        (u) => u.email == email.toLowerCase() && u.passwordHash == hash,
      );
    } catch (_) {
      return null;
    }
  }

  // ── Session ───────────────────────────────────────────────────────────────
  Future<void> saveCurrentUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_currentUserKey);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // ── Books ─────────────────────────────────────────────────────────────────
  Future<List<BookModel>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_booksKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => BookModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _saveBooks(List<BookModel> books) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_booksKey, jsonEncode(books.map((b) => b.toJson()).toList()));
  }

  Future<void> addBook(BookModel book) async {
    final books = await getBooks();
    books.insert(0, book);
    await _saveBooks(books);
  }

  Future<void> updateBook(BookModel updated) async {
    final books = await getBooks();
    final i = books.indexWhere((b) => b.id == updated.id);
    if (i != -1) { books[i] = updated; await _saveBooks(books); }
  }

  Future<void> deleteBook(String id) async {
    final books = await getBooks();
    books.removeWhere((b) => b.id == id);
    await _saveBooks(books);
  }
}
