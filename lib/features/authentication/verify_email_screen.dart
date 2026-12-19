
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.mark_email_unread_outlined, size: 64),
                const SizedBox(height: 20),
                const Text(
                  'Verify your email address',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'We sent a verification link to '
                      '${auth.user?.email ?? 'your email address'}. '
                      'Open the link, then return here.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (auth.errorMessage != null) ...[
                  Text(
                    auth.errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                    final provider =
                    context.read<AuthProvider>();
                    final cafe =
                    context.read<CafeProvider>();

                    final verified =
                    await provider.checkEmailVerification();

                    if (verified) {
                      await cafe.refresh();
                    }

                    if (!context.mounted) return;

                    if (!verified) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Email is not verified yet. '
                                'Check your inbox and spam folder.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text("I've Verified My Email"),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                    final provider =
                    context.read<AuthProvider>();
                    final sent =
                    await provider.resendVerificationEmail();

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      SnackBar(
                        content: Text(
                          sent
                              ? 'Verification email sent.'
                              : provider.errorMessage ??
                              'Could not send email.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Resend Email'),
                ),
                TextButton(
                  onPressed: auth.isLoading
                      ? null
                      : () => context
                      .read<AuthProvider>()
                      .signOut(),
                  child: const Text('Use a Different Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
