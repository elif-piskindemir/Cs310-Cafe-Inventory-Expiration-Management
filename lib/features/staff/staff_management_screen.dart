import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import 'cafe_settings_screen.dart';

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  Widget _staffCard({
    required String name,
    required String role,
    required String description,
  }) {
    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text(description),
        trailing: Chip(
          label: Text(role),
        ),
      ),
    );
  }

  void _inviteTeamMember(BuildContext context, String invitationCode) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Invite Team Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Share this invitation code with your employee:'),
            const SizedBox(height: 16),
            SelectableText(
              invitationCode,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Employees must request access using this code. '
              'The owner must approve their request.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: invitationCode),
              );

              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);

              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invitation code copied!'),
                ),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy Code'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cafeProvider = context.watch<CafeProvider>();
    final user = context.watch<AuthProvider>().user;
    final cafe = cafeProvider.activeCafe;

    if (cafeProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff Management')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (cafe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff Management')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              cafeProvider.errorMessage ??
                  'No cafe selected. Create or join a cafe first.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final isOwner = user != null && user.uid == cafe.ownerId;
    final ownerName = isOwner ? (user.email ?? 'You') : 'Cafe owner';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Management'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Pending join requests',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No pending join requests.',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Current staff of ${cafe.name}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _staffCard(
              name: ownerName,
              role: 'Owner',
              description: 'Can manage cafe and invitations',
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _inviteTeamMember(
                context,
                CafeSettingsScreen.invitationCodeFor(cafe),
              ),
              child: const Text('Invite Team Member'),
            ),
          ],
        ),
      ),
    );
  }
}
