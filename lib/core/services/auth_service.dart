import 'package:firebase_auth/firebase_auth.dart';

/// KSCOS (KIOT Smart Campus Ordering System)
/// Production-level Authentication Service
/// Handles communication with Firebase Authentication
class AuthService {
  // Singleton instance
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream to listen to Authentication State changes
  /// Used in high-level wrappers like AuthGate or Wrapper widget
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get the currently signed-in user
  User? get currentUser => _auth.currentUser;

  /// Login a user with email and password
  /// Returns [User] on success or throws descriptive error message
  Future<User?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw 'An unexpected authentication error occurred. Please try again.';
    }
  }

  /// Register a new student/user account
  /// Returns [User] on success
  Future<User?> registerUser({
    required String email,
    required String password,
  }) async {
    try {
      // Note: College domain validation should be done here or in UI
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw 'Registration failed. Please check your connection.';
    }
  }

  /// Send password reset link to user's college email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    }
  }

  /// Send email verification link to current user
  /// Critical for KIOT Smart Campus security to ensure valid students
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    }
  }

  /// Sign out the current user and clear session
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Logout failed. Please try again.';
    }
  }

  /// Centralized Firebase Error Handler
  /// Converts complex Firebase codes into user-friendly messages
  String _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No student account found for this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this college email.';
      case 'invalid-email':
        return 'The email address format is invalid.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled. Contact Admin.';
      case 'user-disabled':
        return 'This student account has been disabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed. Error code: ${e.code}';
    }
  }
}
