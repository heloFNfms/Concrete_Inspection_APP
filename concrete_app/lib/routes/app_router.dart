import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import 'auth_guard.dart';

class AppRouter {
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      '/': (context) => const AuthGuard(
        child: HomeScreen(),
        requireAuth: true,
        redirectRoute: '/login',
      ),
      '/login': (context) => const AuthGuard(
        child: LoginScreen(),
        requireAuth: false,
        redirectRoute: '/',
      ),
      '/home': (context) => const AuthGuard(
        child: HomeScreen(),
        requireAuth: true,
        redirectRoute: '/login',
      ),
    };
  }
}
