import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';

class BookFormScreen extends StatefulWidget {
  final String? bookId;
  const BookFormScreen({super.key, this.bookId});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _authCtrl  = TextEditingController();
  final _isbnCtrl  = TextEditingController();
  final _qtyCtrl   = TextEditingController();

  final _titleFocus = FocusNode();
  final _authFocus  = FocusNode();
  final _isbnFocus  = FocusNode();
  final _qtyFocus   = FocusNode();

  bool _saving = false;
  bool get _isEdit => widget.bookId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final book = context.read<BookProvider>().findById(widget.bookId!);
        if (book != null) {
          _titleCtrl.text = book.title;
          _authCtrl.text  = book.author;
          _isbnCtrl.text  = book.isbn;
          _qtyCtrl.text   = book.quantity.toString();
        }
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _authCtrl.dispose();
    _isbnCtrl.dispose();  _qtyCtrl.dispose();
    _titleFocus.dispose(); _authFocus.dispose();
    _isbnFocus.dispose();  _qtyFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final bp = context.read<BookProvider>();
    final qty = int.parse(_qtyCtrl.text.trim());

    final ok = _isEdit
      ? await bp.updateBook(
          id: widget.bookId!, title: _titleCtrl.text,
          author: _authCtrl.text, isbn: _isbnCtrl.text, quantity: qty)
      : await bp.addBook(
          title: _titleCtrl.text, author: _authCtrl.text,
          isbn: _isbnCtrl.text, quantity: qty);

    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
        ? (_isEdit ? 'Book updated!' : 'Book added!')
        : 'Something went wrong. Please try again.'),
      backgroundColor: ok ? AppTheme.success : AppTheme.error,
    ));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit book' : 'Add new book'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 560 : double.infinity),
            child: Column(children: [
              // Icon
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  _isEdit ? Icons.edit_note : Icons.add_circle_outline,
                  color: Colors.white, size: 34),
              ),
              const SizedBox(height: 20),

              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(_isEdit ? 'Edit book details' : 'Book details',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(_isEdit ? 'Update the fields below' : 'Fill in the details below',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      const SizedBox(height: 22),

                      CustomTextField(
                        label: 'Book title *', hint: 'e.g. The Great Gatsby',
                        controller: _titleCtrl, prefixIcon: Icons.title,
                        focusNode: _titleFocus, nextFocusNode: _authFocus,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Title is required';
                          if (v.trim().length < 2) return 'Title too short';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'Author *', hint: 'e.g. F. Scott Fitzgerald',
                        controller: _authCtrl, prefixIcon: Icons.person_outline,
                        focusNode: _authFocus, nextFocusNode: _isbnFocus,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Author is required';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'ISBN *', hint: 'e.g. 978-3-16-148410-0',
                        controller: _isbnCtrl, prefixIcon: Icons.qr_code,
                        focusNode: _isbnFocus, nextFocusNode: _qtyFocus,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'ISBN is required';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'Quantity *', hint: 'e.g. 5',
                        controller: _qtyCtrl, prefixIcon: Icons.inventory_2_outlined,
                        keyboardType: TextInputType.number,
                        focusNode: _qtyFocus,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Quantity is required';
                          final n = int.tryParse(v);
                          if (n == null || n < 1) return 'Must be at least 1';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: _saving ? null : _submit,
                        child: _saving
                          ? const SizedBox(width: 22, height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text(_isEdit ? 'Update book' : 'Add book'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
