import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/services/auth_service.dart';

/// Role-based access control enum for KSCOS ecosystem
enum UserRole { student, shopOwner, admin, unknown }

/// KSCOS (KIOT Smart Campus Ordering System)
/// Production-level Authentication Provider
/// Manages global authentication state, loading states, and error handling
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  // Internal State
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isPasswordVisible = false;
  UserRole _userRole = UserRole.unknown;
  StreamSubscription<User?>? _authSubscription;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;
  bool get isPasswordVisible => _isPasswordVisible;
  UserRole get userRole => _userRole;

  AuthProvider() {
    _initializeAuth();
  }

  /// Initialize and listen to Firebase Authentication changes
  void _initializeAuth() {
    _setLoading(true);
    _authSubscription = _authService.authStateChanges.listen((User? user) async {
      _currentUser = user;
      if (user != null) {
        // Prepare for future role fetching from Firestore
        await _fetchUserRole(user.uid);
      } else {
        _userRole = UserRole.unknown;
      }
      _setLoading(false);
      notifyListeners();
    });
  }

  /// Fetch user role from Firestore (Integration ready)
  Future<void> _fetchUserRole(String uid) async {
    try {
      // TODO: Integrate with FirestoreService to get user role
      // var doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      // _userRole = _parseRole(doc.data()?['role']);
      
      // Defaulting to student for initial setup
      _userRole = UserRole.student;
    } catch (e) {
      _userRole = UserRole.unknown;
    }
  }

  /// Login User
  Future<bool> login(String email, String password) async {
    _clearError();
    _setLoading(true);
    
    try {
      _currentUser = await _authService.loginUser(email: email, password: password);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Register New Account
  Future<bool> register(String email, String password) async {
    _clearError();
    _setLoading(true);
    
    try {
      _currentUser = await _authService.registerUser(email: email, password: password);
      // Automatically send verification for new campus accounts
      await _authService.sendEmailVerification();
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Send Password Reset Link
  Future<bool> resetPassword(String email) async {
    _clearError();
    _setLoading(true);
    
    try {
      await _authService.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Sign out from KSCOS
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _currentUser = null;
      _userRole = UserRole.unknown;
    } catch (e) {
      _errorMessage = "Logout failed. Please check your connection.";
    } finally {
      _setLoading(false);
    }
  }

  /// UI Utility: Toggle password field visibility
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  /// Clear any active error messages
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Internal state updater to reduce boilerplate
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  /// Helper to convert string roles to Enum
  UserRole _parseRole(String? role) {
    switch (role?.toLowerCase()) {
      case 'student': return UserRole.student;
      case 'shopowner': return UserRole.shopOwner;
      case 'admin': return UserRole.admin;
      default: return UserRole.unknown;
    }
  }
}
