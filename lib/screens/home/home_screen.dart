import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/book_card.dart';
import '../../models/book_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookProvider>().loadBooks();
    });
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  // ── Logout dialog ─────────────────────────────────────────────────────────
  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error, minimumSize: const Size(0, 40)),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  // ── Delete dialog ─────────────────────────────────────────────────────────
  Future<void> _deleteBook(BookModel book) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete book'),
        content: Text('Delete "${book.title}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error, minimumSize: const Size(0, 40)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final success = await context.read<BookProvider>().deleteBook(book.id);
      if (mounted) _snack(success ? '"${book.title}" deleted.' : 'Delete failed.',
        success ? AppTheme.success : AppTheme.error);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final initial = (user?.name ?? 'U')[0].toUpperCase();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.local_library_rounded, size: 22),
          SizedBox(width: 8),
          Text('LibraryMS'),
        ]),
        actions: [
          PopupMenuButton<String>(
            offset: const Offset(0, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: Colors.white.withAlpha(51),
                  child: Text(initial,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white),
              ]),
            ),
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(user?.email ?? '', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ]),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                onTap: _logout,
                child: const Row(children: [
                  Icon(Icons.logout, size: 18, color: AppTheme.error),
                  SizedBox(width: 8),
                  Text('Sign out', style: TextStyle(color: AppTheme.error)),
                ]),
              ),
            ],
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addBook),
        icon: const Icon(Icons.add),
        label: const Text('Add book'),
      ),

      body: Consumer<BookProvider>(builder: (_, bp, __) {
        return RefreshIndicator(
          onRefresh: bp.loadBooks,
          child: CustomScrollView(slivers: [

            // Stats
            SliverToBoxAdapter(child: _StatsBar(bp: bp)),

            // Search
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search by title, author, or ISBN...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear),
                          onPressed: () { _searchCtrl.clear(); bp.clearSearch(); })
                      : null,
                  ),
                  onChanged: bp.search,
                ),
              ),
            ),

            // Section header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
                child: Row(children: [
                  const Text('Books',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${bp.books.length}',
                      style: const TextStyle(color: AppTheme.primary,
                        fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ]),
              ),
            ),

            // Body
            if (bp.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()))
            else if (bp.books.isEmpty)
              SliverFillRemaining(
                child: _EmptyState(searching: _searchCtrl.text.isNotEmpty))
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final book = bp.books[i];
                    return BookCard(
                      book: book,
                      onEdit: () => Navigator.pushNamed(
                        context, AppRoutes.editBook, arguments: book.id),
                      onDelete: () => _deleteBook(book),
                      onIssue: () async {
                        final ok = await bp.issueBook(book.id);
                        if (mounted) _snack(
                          ok ? 'Book issued successfully.' : 'No copies available.',
                          ok ? AppTheme.success : AppTheme.error);
                      },
                      onReturn: () async {
                        final ok = await bp.returnBook(book.id);
                        if (mounted) _snack(
                          ok ? 'Book returned successfully.' : 'No issued copies.',
                          ok ? AppTheme.success : AppTheme.error);
                      },
                    );
                  },
                  childCount: bp.books.length,
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ]),
        );
      }),
    );
  }
}

// ── Stats bar ─────────────────────────────────────────────────────────────────
class _StatsBar extends StatelessWidget {
  final BookProvider bp;
  const _StatsBar({required this.bp});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
    child: Row(children: [
      _Stat(label: 'Total',     value: '${bp.totalBooks}',     color: AppTheme.primary,
        icon: Icons.library_books_outlined),
      const SizedBox(width: 10),
      _Stat(label: 'Available', value: '${bp.availableBooks}', color: AppTheme.success,
        icon: Icons.check_circle_outline),
      const SizedBox(width: 10),
      _Stat(label: 'Issued',    value: '${bp.issuedBooks}',    color: AppTheme.accent,
        icon: Icons.outbox_outlined),
    ]),
  );
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _Stat({required this.label, required this.value,
    required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider.withAlpha(77)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(
          fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
      ]),
    ),
  );
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final bool searching;
  const _EmptyState({required this.searching});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          searching ? Icons.search_off : Icons.library_books_outlined,
          size: 72, color: AppTheme.divider),
        const SizedBox(height: 16),
        Text(searching ? 'No books found' : 'No books yet',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Text(
          searching
            ? 'Try a different search term'
            : 'Tap the button below to add your first book',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        if (!searching) ...[
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.addBook),
            icon: const Icon(Icons.add),
            label: const Text('Add book'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(180, 48)),
          ),
        ],
      ]),
    ),
  );
}
