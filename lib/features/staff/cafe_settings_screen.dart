
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/cafe.dart';
import '../../providers/cafe_provider.dart';
import 'staff_management_screen.dart';

class CafeSettingsScreen extends StatelessWidget {
  const CafeSettingsScreen({super.key});

  static String invitationCodeFor(Cafe cafe) {
    final id = cafe.id.toUpperCase();
    return 'CAFE-${id.length > 6 ? id.substring(0, 6) : id}';
  }

  Future<void> _copyCode(BuildContext context, String invitationCode) async {
    await Clipboard.setData(
      ClipboardData(text: invitationCode),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invitation code copied!'),
      ),
    );
  }

  void _showRotateInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rotate Invitation Code'),
        content: const Text(
          'Invitation code rotation will be connected '
              'to the cafe workspace in a later development step.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cafeProvider = context.watch<CafeProvider>();
    final cafe = cafeProvider.activeCafe;

    if (cafeProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cafe Settings')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (cafe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cafe Settings')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              cafeProvider.errorMessage ?? 'No cafe selected. Create or join a cafe first.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final invitationCode = invitationCodeFor(cafe);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cafe Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Cafe name',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.store),
                title: Text(cafe.name),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Invitation code',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      invitationCode,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Share this code with employees who '
                          'want to join your cafe.',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => _copyCode(context, invitationCode),
                          icon: const Icon(Icons.copy),
                          label: const Text('Copy Code'),
                        ),
                        TextButton(
                          onPressed: () => _showRotateInfo(context),
                          child: const Text('Rotate Code'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Roles & Permissions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            const Card(
              child: ListTile(
                leading: Icon(Icons.admin_panel_settings),
                title: Text('Owner'),
                subtitle: Text(
                  'Can manage staff, invitations, cafe settings, '
                      'and inventory.',
                ),
              ),
            ),

            const Card(
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('Barista'),
                subtitle: Text(
                  'Can view inventory and record deliveries, '
                      'consumption, and waste. Cannot manage staff '
                      'or cafe settings.',
                ),
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const StaffManagementScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.groups),
              label: const Text('Manage Staff'),
            ),
          ],
        ),
      ),
    );
  }
}
