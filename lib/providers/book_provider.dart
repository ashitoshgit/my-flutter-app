import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/book_model.dart';
import '../services/local_storage_service.dart';

class BookProvider extends ChangeNotifier {
  final _storage = LocalStorageService();

  List<BookModel> _books  = [];
  bool   _loading = false;
  String _query   = '';
  String? _error;

  bool   get isLoading => _loading;
  String? get errorMessage => _error;

  int get totalBooks    => _books.length;
  int get availableBooks => _books.where((b) => b.isAvailable).length;
  int get issuedBooks   => _books.fold(0, (s, b) => s + b.issuedCount);

  List<BookModel> get books {
    if (_query.isEmpty) return List.from(_books);
    final q = _query.toLowerCase();
    return _books.where((b) =>
      b.title.toLowerCase().contains(q) ||
      b.author.toLowerCase().contains(q) ||
      b.isbn.toLowerCase().contains(q)).toList();
  }

  // ── Load ──────────────────────────────────────────────────────────────────
  Future<void> loadBooks() async {
    _loading = true; notifyListeners();
    try {
      _books = await _storage.getBooks();
    } catch (e) {
      _error = 'Failed to load books.';
    }
    _loading = false; notifyListeners();
  }

  // ── Add ───────────────────────────────────────────────────────────────────
  Future<bool> addBook({required String title, required String author,
      required String isbn, required int quantity}) async {
    try {
      final book = BookModel(
        id: const Uuid().v4(), title: title.trim(),
        author: author.trim(), isbn: isbn.trim(),
        quantity: quantity, issuedCount: 0,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      await _storage.addBook(book);
      _books.insert(0, book);
      notifyListeners(); return true;
    } catch (_) { return false; }
  }

  // ── Update ────────────────────────────────────────────────────────────────
  Future<bool> updateBook({required String id, required String title,
      required String author, required String isbn, required int quantity}) async {
    try {
      final i = _books.indexWhere((b) => b.id == id);
      if (i == -1) return false;
      final updated = _books[i].copyWith(
        title: title.trim(), author: author.trim(),
        isbn: isbn.trim(), quantity: quantity, updatedAt: DateTime.now(),
      );
      await _storage.updateBook(updated);
      _books[i] = updated;
      notifyListeners(); return true;
    } catch (_) { return false; }
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  Future<bool> deleteBook(String id) async {
    try {
      await _storage.deleteBook(id);
      _books.removeWhere((b) => b.id == id);
      notifyListeners(); return true;
    } catch (_) { return false; }
  }

  // ── Issue ─────────────────────────────────────────────────────────────────
  Future<bool> issueBook(String id) async {
    final i = _books.indexWhere((b) => b.id == id);
    if (i == -1 || !_books[i].isAvailable) return false;
    final updated = _books[i].copyWith(
      issuedCount: _books[i].issuedCount + 1, updatedAt: DateTime.now());
    await _storage.updateBook(updated);
    _books[i] = updated; notifyListeners(); return true;
  }

  // ── Return ────────────────────────────────────────────────────────────────
  Future<bool> returnBook(String id) async {
    final i = _books.indexWhere((b) => b.id == id);
    if (i == -1 || _books[i].issuedCount == 0) return false;
    final updated = _books[i].copyWith(
      issuedCount: _books[i].issuedCount - 1, updatedAt: DateTime.now());
    await _storage.updateBook(updated);
    _books[i] = updated; notifyListeners(); return true;
  }

  // ── Search ────────────────────────────────────────────────────────────────
  void search(String q) { _query = q; notifyListeners(); }
  void clearSearch()    { _query = ''; notifyListeners(); }

  BookModel? findById(String id) {
    try { return _books.firstWhere((b) => b.id == id); } catch (_) { return null; }
  }
}
