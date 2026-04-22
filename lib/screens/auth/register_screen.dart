import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _confCtrl  = TextEditingController();

  final _nameFocus  = FocusNode();
  final _emailFocus = FocusNode();
  final _passFocus  = FocusNode();
  final _confFocus  = FocusNode();

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confCtrl.dispose();
    _nameFocus.dispose(); _emailFocus.dispose();
    _passFocus.dispose(); _confFocus.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMessage ?? 'Registration failed.'),
        backgroundColor: AppTheme.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 480 : double.infinity),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                    icon: const Icon(Icons.arrow_back_ios, size: 16),
                    label: const Text('Back to login'),
                    style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(children: [
                              Container(
                                width: 46, height: 46,
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withAlpha(26),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.person_add_outlined, color: AppTheme.primary),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Create account',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                                  Text('Join LibraryMS today',
                                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                                ],
                              ),
                            ]),
                            const SizedBox(height: 24),

                            CustomTextField(
                              label: 'Full name', hint: 'John Doe',
                              controller: _nameCtrl, prefixIcon: Icons.person_outline,
                              focusNode: _nameFocus, nextFocusNode: _emailFocus,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Name is required';
                                if (v.trim().length < 2) return 'Name too short';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            CustomTextField(
                              label: 'Email address', hint: 'you@example.com',
                              controller: _emailCtrl, prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              focusNode: _emailFocus, nextFocusNode: _passFocus,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Email is required';
                                if (!RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,}$').hasMatch(v.trim()))
                                  return 'Enter a valid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            CustomTextField(
                              label: 'Password', hint: 'At least 6 characters',
                              controller: _passCtrl, prefixIcon: Icons.lock_outline,
                              isPassword: true,
                              focusNode: _passFocus, nextFocusNode: _confFocus,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Password is required';
                                if (v.length < 6) return 'Minimum 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            CustomTextField(
                              label: 'Confirm password', hint: 'Re-enter your password',
                              controller: _confCtrl, prefixIcon: Icons.lock_outline,
                              isPassword: true, focusNode: _confFocus,
                              textInputAction: TextInputAction.done,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Please confirm your password';
                                if (v != _passCtrl.text) return 'Passwords do not match';
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            Consumer<AuthProvider>(builder: (_, auth, __) =>
                              ElevatedButton(
                                onPressed: auth.status == AuthStatus.loading ? null : _register,
                                child: auth.status == AuthStatus.loading
                                  ? const SizedBox(width: 22, height: 22,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : const Text('Create account'),
                              ),
                            ),

                            const SizedBox(height: 16),
                            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              const Text('Already have an account? ',
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                              TextButton(
                                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero, minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                child: const Text('Sign in'),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
