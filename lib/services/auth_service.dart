import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Current User
  User? get currentUser => _auth.currentUser;

  // Auth State Changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register New User
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_getErrorMessage(e.code));
    }
  }

  // Login User
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_getErrorMessage(e.code));
    }
  }

  // Send Password Reset Email
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_getErrorMessage(e.code));
    }
  }

  // Email Verification
  Future<void> sendEmailVerification() async {
    if (_auth.currentUser != null &&
        !_auth.currentUser!.emailVerified) {
      await _auth.currentUser!.sendEmailVerification();
    }
  }

  // Reload Current User
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  // Check Email Verification
  bool get isEmailVerified {
    return _auth.currentUser?.emailVerified ?? false;
  }

  // Update Display Name
  Future<void> updateName(String name) async {
    if (_auth.currentUser != null) {
      await _auth.currentUser!.updateDisplayName(name);
      await _auth.currentUser!.reload();
    }
  }

  // Update Password
  Future<void> updatePassword(String newPassword) async {
    if (_auth.currentUser != null) {
      await _auth.currentUser!
          .updatePassword(newPassword.trim());
    }
  }

  // Update Email
  Future<void> updateEmail(String newEmail) async {
    if (_auth.currentUser != null) {
      await _auth.currentUser!
          .verifyBeforeUpdateEmail(newEmail.trim());
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Delete Account
  Future<void> deleteAccount() async {
    if (_auth.currentUser != null) {
      await _auth.currentUser!.delete();
    }
  }

  // Error Messages
  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Invalid email address';

      case 'user-disabled':
        return 'This account has been disabled';

      case 'user-not-found':
        return 'No account found';

      case 'wrong-password':
        return 'Incorrect password';

      case 'email-already-in-use':
        return 'Email already exists';

      case 'weak-password':
        return 'Password should be at least 6 characters';

      case 'network-request-failed':
        return 'No Internet Connection';

      case 'too-many-requests':
        return 'Too many attempts. Try again later';

      case 'invalid-credential':
        return 'Invalid email or password';

      default:
        return 'Authentication Failed';
    }
  }
}