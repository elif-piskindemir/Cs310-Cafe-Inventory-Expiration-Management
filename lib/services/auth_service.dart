
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  // Also emits updates after user.reload().
  Stream<User?> get authStateChanges => _auth.userChanges();

  // REGISTER
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // LOGIN
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // SEND EMAIL VERIFICATION
  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user.');
    }

    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // CHECK EMAIL VERIFICATION STATUS
  Future<bool> refreshEmailVerification() async {
    final user = _auth.currentUser;

    if (user == null) {
      return false;
    }

    await user.reload();

    final refreshedUser = _auth.currentUser;

    if (refreshedUser == null) {
      return false;
    }

    // Refresh claims used by Firebase Security Rules.
    if (refreshedUser.emailVerified) {
      await refreshedUser.getIdToken(true);
    }

    return refreshedUser.emailVerified;
  }

  // SEND PASSWORD RESET EMAIL
  Future<void> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim();

    if (normalizedEmail.isEmpty) {
      throw ArgumentError('Email address cannot be empty.');
    }

    await _auth.sendPasswordResetEmail(
      email: normalizedEmail,
    );
  }

  // LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
