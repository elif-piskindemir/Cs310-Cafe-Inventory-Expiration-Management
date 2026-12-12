
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/cafe.dart';
import '../services/cafe_service.dart';

class CafeProvider extends ChangeNotifier {
  final CafeService _service;
  final FirebaseAuth _auth;

  late final StreamSubscription<User?> _subscription;

  Cafe? _activeCafe;
  bool _isLoading = true;
  String? _errorMessage;
  int _generation = 0;
  bool _disposed = false;

  CafeProvider({
    CafeService? service,
    FirebaseAuth? auth,
  })  : _service = service ?? CafeService(),
        _auth = auth ?? FirebaseAuth.instance {
    _subscription = _auth.authStateChanges().listen(
          (user) => unawaited(_restoreCafe(user)),
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Unable to check your workspace.';
        _notify();
      },
    );
  }

  Cafe? get activeCafe => _activeCafe;
  String? get activeCafeId => _activeCafe?.id;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _restoreCafe(User? user) async {
    final generation = ++_generation;

    _activeCafe = null;
    _errorMessage = null;
    _isLoading = user != null;
    _notify();

    if (user == null) return;

    try {
      final cafe = await _service.getActiveCafe(user.uid);

      if (generation != _generation || _disposed) return;

      _activeCafe = cafe;
    } on FirebaseException catch (e) {
      if (generation != _generation || _disposed) return;

      _errorMessage = e.code == 'permission-denied'
          ? 'Permission denied while loading your cafe.'
          : 'Unable to load your cafe: ${e.message ?? e.code}';
    } catch (_) {
      if (generation != _generation || _disposed) return;

      _errorMessage = 'Unable to restore your cafe.';
    } finally {
      if (generation == _generation && !_disposed) {
        _isLoading = false;
        _notify();
      }
    }
  }

  Future<Cafe> createCafe(String name) async {
    final generation = _generation;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final cafe = await _service.createCafe(name);

      if (generation != _generation || _disposed) {
        throw StateError('Authentication changed during cafe creation.');
      }

      _activeCafe = cafe;
      return cafe;
    } catch (_) {
      if (generation == _generation && !_disposed) {
        _errorMessage = 'Could not create the cafe.';
      }
      rethrow;
    } finally {
      if (generation == _generation && !_disposed) {
        _isLoading = false;
        _notify();
      }
    }
  }

  Future<void> refresh() {
    return _restoreCafe(_auth.currentUser);
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _subscription.cancel();
    super.dispose();
  }
}
