
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../navigation/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../services/cafe_service.dart';

class CreateJoinCafeScreen extends StatefulWidget {
  const CreateJoinCafeScreen({super.key});

  @override
  State<CreateJoinCafeScreen> createState() =>
      _CreateJoinCafeScreenState();
}

class _CreateJoinCafeScreenState extends State<CreateJoinCafeScreen> {
  final _joinFormKey = GlobalKey<FormState>();
  final _inviteCodeController = TextEditingController();

  final CafeService _cafeService = CafeService();

  bool _isCreatingCafe = false;

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.signOut();

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Could not sign out.',
          ),
        ),
      );
    }
  }

  Future<void> _createCafe() async {
    if (_isCreatingCafe) return;

    final formKey = GlobalKey<FormState>();
    String cafeName = '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create a Cafe'),
        content: Form(
          key: formKey,
          child: TextFormField(
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Cafe name',
              hintText: 'e.g. Neighborhood Cafe',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              cafeName = value.trim();
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Cafe name is required';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, cafeName);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _isCreatingCafe = true;
    });

    try {
      final cafe = await _cafeService.createCafe(result);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${cafe.name} created successfully!',
          ),
        ),
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
            (route) => false,
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      final message = e.code == 'permission-denied'
          ? 'Permission denied. Check your Firestore security rules.'
          : 'Could not create cafe: ${e.message ?? e.code}';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong while creating the cafe: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingCafe = false;
        });
      }
    }
  }

  Future<void> _requestToJoin() async {
    if (!_joinFormKey.currentState!.validate()) return;

    final code = _inviteCodeController.text.trim().toUpperCase();

    final continueToDemo = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Join Request'),
        content: Text(
          'Demo request for invitation code $code.\n\n'
              'In the completed app, the cafe owner must approve '
              'your request before you can access inventory.\n\n'
              'For this UI demo, you can preview the dashboard.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Continue to Demo'),
          ),
        ],
      ),
    );

    if (!mounted || continueToDemo != true) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
          (route) => false,
    );
  }

  @override
  void dispose() {
    _inviteCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create or Join Cafe'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'How will you use CafeStock?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Owner workspace creation
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Create a cafe workspace',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'For owners: name your cafe and invite staff.',
                          ),

                          const SizedBox(height: 20),

                          FilledButton(
                            onPressed: _isCreatingCafe
                                ? null
                                : _createCafe,
                            child: _isCreatingCafe
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Text('Create Cafe'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Employee invitation code
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _joinFormKey,
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Join an existing cafe',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'For baristas: enter an owner invitation code.',
                            ),

                            const SizedBox(height: 20),

                            TextFormField(
                              controller: _inviteCodeController,
                              textCapitalization:
                              TextCapitalization.characters,
                              decoration: const InputDecoration(
                                labelText: 'Invitation code',
                                hintText: 'e.g. CAFE-8294',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Invitation code is required';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            OutlinedButton(
                              onPressed: _requestToJoin,
                              child: const Text('Request to Join'),
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Join requests stay pending until an owner approves.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
