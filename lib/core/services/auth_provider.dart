import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

/// Role-based access control for KSCOS ecosystem
enum UserRole { student, shopOwner, admin }

/// KSCOS (KIOT Smart Campus Ordering System)
/// Production-level Authentication Provider
/// 
/// This provider manages the global authentication state, user sessions,
/// and role-based access for the smart campus platform.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  // Internal state
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isPasswordVisible = false;
  UserRole? _userRole;
  StreamSubscription<User?>? _authSubscription;

  /// Constructor with Dependency Injection for AuthService
  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    initializeAuth();
  }

  // --- Getters ---
  
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;
  bool get isPasswordVisible => _isPasswordVisible;
  UserRole? get userRole => _userRole;

  // --- Initialization ---

  /// Listens to Firebase Auth state changes and updates local state
  void initializeAuth() {
    _authSubscription?.cancel();
    _authSubscription = _authService.authStateChanges.listen((User? user) {
      _currentUser = user;
      if (user == null) {
        _userRole = null;
      }
      notifyListeners();
    });
  }

  // --- Core Methods ---

  /// Authenticate user with college email and password
  Future<void> login(String email, String password) async {
    _setLoading(true);
    _clearError(notify: false);

    try {
      _currentUser = await _authService.loginUser(
        email: email,
        password: password,
      );
      // In a real app, you would fetch the user's role from Firestore here
      // For now, we prepare the state for future role-based logic
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Register a new campus account
  Future<void> register(String email, String password) async {
    _setLoading(true);
    _clearError(notify: false);

    try {
      _currentUser = await _authService.registerUser(
        email: email,
        password: password,
      );
      // Automatically send verification for campus security
      await _authService.sendEmailVerification();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out the current user and clear local session data
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _currentUser = null;
      _userRole = null;
      _clearError(notify: false);
    } catch (e) {
      _errorMessage = 'Logout failed. Please check your connection.';
    } finally {
      _setLoading(false);
    }
  }

  /// Request a password reset link to be sent to the user's email
  Future<void> resetPassword(String email) async {
    _setLoading(true);
    _clearError(notify: false);

    try {
      await _authService.sendPasswordResetEmail(email);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // --- UI State Helpers ---

  /// Toggles visibility of password fields in Login/Register screens
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  /// Manually clear the current error message
  void clearError() {
    _clearError();
  }

  // --- Private Helpers ---

  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  void _clearError({bool notify = true}) {
    if (_errorMessage != null) {
      _errorMessage = null;
      if (notify) notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
