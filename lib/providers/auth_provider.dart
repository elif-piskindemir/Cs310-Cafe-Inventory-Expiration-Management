
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  late final StreamSubscription<User?> _authSubscription;

  User? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _user = _authService.currentUser;

    _authSubscription = _authService.authStateChanges.listen(
          (user) {
        _user = user;
        _isInitialized = true;
        notifyListeners();
      },
      onError: (Object error) {
        _errorMessage = 'Unable to check authentication status.';
        _isInitialized = true;
        notifyListeners();
      },
    );
  }

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isEmailVerified => _user?.emailVerified ?? false;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;

  // LOGIN
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    try {
      final result = await _authService.signIn(
        email: email,
        password: password,
      );

      _user = result.user;
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // SIGNUP + SEND VERIFICATION EMAIL
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    try {
      final result = await _authService.signUp(
        email: email,
        password: password,
      );

      _user = result.user;

      // Account creation and email delivery are separate operations.
      // An email failure must not be reported as registration failure.
      try {
        await _authService.sendVerificationEmail();
      } catch (_) {
        _errorMessage =
        'Account created, but the verification email '
            'could not be sent. Please select Resend Email.';
      }

      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      return false;
    } catch (_) {
      _errorMessage = 'Registration failed. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // RESEND VERIFICATION EMAIL
  Future<bool> resendVerificationEmail() async {
    _setLoading(true);

    try {
      await _authService.sendVerificationEmail();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      return false;
    } catch (_) {
      _errorMessage = 'Could not send verification email.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // RELOAD VERIFICATION STATUS
  Future<bool> checkEmailVerification() async {
    _setLoading(true);

    try {
      final verified =
      await _authService.refreshEmailVerification();

      _user = _authService.currentUser;
      return verified;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      return false;
    } catch (_) {
      _errorMessage = 'Could not check email verification status.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // FORGOT PASSWORD
  Future<bool> requestPasswordReset(String email) async {
    _setLoading(true);

    try {
      await _authService.sendPasswordReset(email);
      return true;
    } on FirebaseAuthException catch (e) {
      // Avoid revealing whether an email has an account.
      if (e.code == 'user-not-found') {
        return true;
      }

      _errorMessage = _friendlyError(e.code);
      return false;
    } catch (_) {
      _errorMessage = 'Could not request a password reset.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // LOGOUT
  Future<bool> signOut() async {
    _setLoading(true);

    try {
      await _authService.signOut();
      _user = null;
      return true;
    } catch (_) {
      _errorMessage = 'Could not sign out. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;

    if (value) {
      _errorMessage = null;
    }

    notifyListeners();
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Please check your internet connection.';
      case 'operation-not-allowed':
        return 'Email/password authentication is not enabled.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
