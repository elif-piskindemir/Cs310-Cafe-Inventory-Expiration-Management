
import 'package:flutter/material.dart';

import '../features/authentication/login_screen.dart';
import '../features/authentication/signup_screen.dart';
import 'auth_gate.dart';

class AppRoutes {
  static const String root = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String createJoinCafe = '/create-join-cafe';

  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String consumeStock = '/consume-stock';

  static final Map<String, WidgetBuilder> routes = {
    root: (_) => const AuthGate(),
    login: (_) => const LoginScreen(),
    signup: (_) => const SignUpScreen(),
    home: (_) => const AuthGate(),
    createJoinCafe: (_) => const AuthGate(),
  };
}
