import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/books/book_form_screen.dart';

class AppRoutes {
  static const splash   = '/';
  static const login    = '/login';
  static const register = '/register';
  static const home     = '/home';
  static const addBook  = '/add-book';
  static const editBook = '/edit-book';

  static Map<String, WidgetBuilder> get routes => {
    splash:   (_) => const SplashScreen(),
    login:    (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    home:     (_) => const HomeScreen(),
    addBook:  (_) => const BookFormScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings s) {
    if (s.name == editBook) {
      return MaterialPageRoute(
        builder: (_) => BookFormScreen(bookId: s.arguments as String?),
        settings: s,
      );
    }
    return MaterialPageRoute(builder: (_) => const SplashScreen());
  }
}
