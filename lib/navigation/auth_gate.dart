
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cafe_provider.dart';
import '../features/authentication/login_screen.dart';
import '../features/authentication/create_join_cafe_screen.dart';
import 'main_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    final cafe = context.watch<CafeProvider>();

    if (cafe.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (cafe.errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(cafe.errorMessage!),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: cafe.refresh,
                child: const Text('Retry'),
              ),
              TextButton(
                onPressed: () =>
                    context.read<AuthProvider>().signOut(),
                child: const Text('Log Out'),
              ),
            ],
          ),
        ),
      );
    }

    if (cafe.activeCafe == null) {
      return const CreateJoinCafeScreen();
    }

    return const MainShell();
  }
}
