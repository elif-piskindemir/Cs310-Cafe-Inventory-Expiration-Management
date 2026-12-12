
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../features/authentication/login_screen.dart';

class AuthGate extends StatelessWidget {
  final Widget signedInPage;

  const AuthGate({
    super.key,
    required this.signedInPage,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    return signedInPage;
  }
}
