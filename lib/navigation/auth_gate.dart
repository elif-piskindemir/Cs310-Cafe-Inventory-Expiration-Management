
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cafe_provider.dart';

import '../features/authentication/login_screen.dart';
import '../features/authentication/verify_email_screen.dart';
import '../features/authentication/create_join_cafe_screen.dart';

import 'main_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Wait for Firebase to restore the authentication session.
    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // 1. Not signed in -> Login
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    // 2. Signed in but email unverified -> Verification
    if (!auth.isEmailVerified) {
      return const VerifyEmailScreen();
    }

    // 3. Verified -> Load cafe workspace
    final cafe = context.watch<CafeProvider>();

    if (cafe.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (cafe.errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cafe.errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: cafe.refresh,
                  child: const Text('Retry'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      context.read<AuthProvider>().signOut(),
                  child: const Text('Log Out'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 4. Verified but no workspace -> Create or Join Cafe
    if (cafe.activeCafe == null) {
      return const CreateJoinCafeScreen();
    }

    // 5. Verified with workspace -> Dashboard
    return const MainShell();
  }
}
