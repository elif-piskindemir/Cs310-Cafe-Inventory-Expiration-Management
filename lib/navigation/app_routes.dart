
import 'package:flutter/material.dart';

import '../features/authentication/login_screen.dart';
import '../features/authentication/signup_screen.dart';
import 'main_shell.dart';
import '../features/authentication/create_join_cafe_screen.dart';
import 'auth_gate.dart';

class AppRoutes {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String root = '/';

  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String consumeStock = '/consume-stock';
  static const String createJoinCafe = '/create-join-cafe';

  static final Map<String, WidgetBuilder> routes = {

    root: (context) => const AuthGate(
      signedInPage: CreateJoinCafeScreen(),
    ),
    login: (context) => const LoginScreen(),
    home: (context) => const AuthGate(
      signedInPage: MainShell(),
    ),
    createJoinCafe: (context) => const AuthGate(
      signedInPage: CreateJoinCafeScreen(),
    ),
    signup: (context) => const SignUpScreen(),
  };
}
