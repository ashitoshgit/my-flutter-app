import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _emailFocus   = FocusNode();
  final _passFocus    = FocusNode();

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose();
    _emailFocus.dispose(); _passFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(email: _emailCtrl.text, password: _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMessage ?? 'Login failed.'),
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
                children: [
                  // ── Logo
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.local_library_rounded, size: 44, color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  const Text('LibraryMS',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                  const SizedBox(height: 4),
                  const Text('Library Management System',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  const SizedBox(height: 32),

                  // ── Card
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Welcome back',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            const Text('Sign in to manage your library',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                            const SizedBox(height: 24),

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
                              isPassword: true, focusNode: _passFocus,
                              textInputAction: TextInputAction.done,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Password is required';
                                if (v.length < 6) return 'Minimum 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            Consumer<AuthProvider>(builder: (_, auth, __) =>
                              ElevatedButton(
                                onPressed: auth.status == AuthStatus.loading ? null : _login,
                                child: auth.status == AuthStatus.loading
                                  ? const SizedBox(width: 22, height: 22,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : const Text('Sign in'),
                              ),
                            ),

                            const SizedBox(height: 20),
                            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              const Text("Don't have an account? ",
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                              TextButton(
                                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.register),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero, minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                child: const Text('Register'),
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
