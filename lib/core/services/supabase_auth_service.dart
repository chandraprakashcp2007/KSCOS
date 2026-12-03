import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/models/user_role.dart';
import 'app_preferences_service.dart';
import 'demo_auth_configuration.dart';
import 'supabase_backend_configuration.dart';

/// A session whose identity and role were returned by Supabase.
class AuthenticatedUserSession {
  final String userId;
  final String email;
  final String fullName;
  final UserRole role;
  final String? assignedShopId;
  final String jwtToken;
  final bool isAuthenticated;
  final bool isDemo;

  const AuthenticatedUserSession({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    this.assignedShopId,
    required this.jwtToken,
    this.isAuthenticated = true,
    this.isDemo = false,
  });

  static const unauthenticated = AuthenticatedUserSession(
    userId: '',
    email: '',
    fullName: 'Guest',
    role: UserRole.student,
    jwtToken: '',
    isAuthenticated: false,
  );
}

abstract interface class AuthSessionSource {
  bool get isConfigured;
  String? get currentUserId;
  String? get currentEmail;
  bool get currentEmailIsVerified;
  String? get currentAccessToken;
  Stream<bool> get authEvents;
  Future<Map<String, dynamic>?> loadProfile(String userId);
  Future<void> signOut();
}

abstract interface class LocalAuthSessionSource {
  Future<void> signOutLocally();
}

class _SupabaseAuthSessionSource
    implements AuthSessionSource, LocalAuthSessionSource {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  bool get isConfigured {
    if (!SupabaseBackendRuntime.status.isReady) return false;
    try {
      _client;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  String? get currentEmail => _client.auth.currentUser?.email;

  @override
  bool get currentEmailIsVerified =>
      _client.auth.currentUser?.emailConfirmedAt != null;

  @override
  String? get currentAccessToken => _client.auth.currentSession?.accessToken;

  @override
  Stream<bool> get authEvents =>
      _client.auth.onAuthStateChange.map((event) => event.session != null);

  @override
  Future<Map<String, dynamic>?> loadProfile(String userId) => _client
      .from('profiles')
      .select('role, full_name, assigned_shop_id')
      .eq('id', userId)
      .maybeSingle();

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> signOutLocally() =>
      _client.auth.signOut(scope: SignOutScope.local);
}

/// Authentication backed by Supabase Auth and the server-owned profiles table.
///
/// The requested portal is only a hint: access is granted after reading the
/// role and shop assignment from the authenticated user's database profile.
class SupabaseAuthService extends ChangeNotifier {
  SupabaseAuthService({AuthSessionSource? sessionSource, this._preferences})
    : _sessionSource = sessionSource ?? _SupabaseAuthSessionSource();

  static const _demoEmailKey = 'kscos.demo_student.email.v1';
  static const _demoCreatedAtKey = 'kscos.demo_student.created_at.v1';
  static const demoSessionLifetime = Duration(hours: 12);

  final AuthSessionSource _sessionSource;
  final SharedPreferences? _preferences;
  AuthenticatedUserSession _currentSession =
      AuthenticatedUserSession.unauthenticated;
  StreamSubscription<bool>? _authEvents;
  Timer? _demoExpiryTimer;
  int _authEpoch = 0;

  AuthenticatedUserSession get currentSession => _currentSession;

  /// Lets GoRouter re-check access when Supabase restores, refreshes or ends a session.
  void attachAuthListener() {
    if (!isConfigured || _authEvents != null) return;
    _authEvents = _sessionSource.authEvents.listen(
      (hasSession) {
        if (!hasSession) {
          if (_currentSession.isDemo) return;
          _authEpoch++;
          _setSession(AuthenticatedUserSession.unauthenticated);
        } else if (!_currentSession.isDemo) {
          unawaited(restoreSession());
        }
      },
      onError: (_) {
        if (_currentSession.isDemo) return;
        _authEpoch++;
        _setSession(AuthenticatedUserSession.unauthenticated);
      },
    );
  }

  void _setSession(AuthenticatedUserSession session) {
    final previous = _currentSession;
    final unchanged =
        previous.userId == session.userId &&
        previous.email == session.email &&
        previous.fullName == session.fullName &&
        previous.role == session.role &&
        previous.assignedShopId == session.assignedShopId &&
        previous.jwtToken == session.jwtToken &&
        previous.isAuthenticated == session.isAuthenticated &&
        previous.isDemo == session.isDemo;
    if (unchanged) return;
    _currentSession = session;
    notifyListeners();
  }

  @override
  void dispose() {
    _demoExpiryTimer?.cancel();
    unawaited(_authEvents?.cancel());
    super.dispose();
  }

  bool get isConfigured => _sessionSource.isConfigured;

  static String signInErrorMessage(Object error) {
    if (error is StateError) return error.message;
    if (error is ArgumentError) return error.message.toString();
    final message = error.toString().toLowerCase();
    if (message.contains('verify your kiot college email') ||
        message.contains('email not confirmed') ||
        message.contains('email is not confirmed')) {
      return 'Verify your KIOT college email before signing in.';
    }
    if (message.contains('invalid login credentials') ||
        message.contains('invalid credentials') ||
        message.contains('invalid password')) {
      return 'Email or password is incorrect. Check your details and try again.';
    }
    if (message.contains('not authorized for the selected portal') ||
        message.contains('campus role is not configured') ||
        message.contains('not assigned to a kscos campus role')) {
      return 'This account is not assigned to the selected KSCOS role.';
    }
    if (message.contains('socketexception') ||
        message.contains('failed host lookup') ||
        message.contains('connection timed out') ||
        message.contains('network is unreachable') ||
        message.contains('handshakeexception')) {
      return 'Network connection failed. Check your internet and try again.';
    }
    return 'Sign-in failed. Check your credentials and assigned campus role.';
  }

  static const emailVerificationRedirectUri =
      'kscos://auth-callback/auth-verified';
  static const passwordRecoveryRedirectUri =
      'kscos://auth-callback/reset-password';

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String? validateEmail(String email) {
    final normalized = normalizeEmail(email);
    if (normalized.length > 254 || normalized.isEmpty) {
      return 'Enter your KIOT college email address.';
    }
    final parts = normalized.split('@');
    if (parts.length != 2) return 'Enter a valid KIOT college email address.';
    final localPart = parts.first;
    if (localPart.isEmpty ||
        localPart.length > 64 ||
        localPart.startsWith('.') ||
        localPart.endsWith('.') ||
        localPart.contains('..') ||
        !RegExp(r"^[a-z0-9.!#$%&'*+/=?^_`{|}~-]+$").hasMatch(localPart)) {
      return 'Enter a valid KIOT college email address.';
    }
    if (parts.last != 'kiot.ac.in') {
      return 'Use your KIOT college email ending in @kiot.ac.in.';
    }
    return null;
  }

  static String? validatePassword(String password) {
    if (password.length < 12) return 'Use at least 12 characters.';
    if (!RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password) ||
        !RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return 'Include uppercase, lowercase, a number, and a symbol.';
    }
    return null;
  }

  /// Registers a student account. Role assignment is always server-owned.
  Future<String> signUpStudent({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (fullName.trim().length < 2 || fullName.trim().length > 100) {
      throw ArgumentError('Enter your full name (2 to 100 characters).');
    }
    final emailIssue = validateEmail(email);
    if (emailIssue != null) throw ArgumentError(emailIssue);
    final passwordIssue = validatePassword(password);
    if (passwordIssue != null) throw ArgumentError(passwordIssue);
    if (!isConfigured) {
      throw StateError(SupabaseBackendRuntime.status.message);
    }

    final response = await Supabase.instance.client.auth.signUp(
      email: normalizeEmail(email),
      password: password,
      data: {'full_name': fullName.trim()},
      emailRedirectTo: emailVerificationRedirectUri,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Account creation did not return an account.');
    }
    if (response.session != null) {
      await restoreSession();
    }
    return user.id;
  }

  Future<AuthenticatedUserSession> signIn({
    required String email,
    required String password,
    required UserRole requestedRole,
  }) async {
    final emailIssue = validateEmail(email);
    if (emailIssue != null) throw ArgumentError(emailIssue);
    if (!isConfigured) {
      throw StateError(SupabaseBackendRuntime.status.message);
    }

    await _clearDemoSession();
    _setSession(AuthenticatedUserSession.unauthenticated);
    final operationEpoch = ++_authEpoch;
    final client = Supabase.instance.client;
    final response = await client.auth.signInWithPassword(
      email: normalizeEmail(email),
      password: password,
    );
    if (operationEpoch != _authEpoch) {
      throw const AuthException('Sign-in was superseded by a session change.');
    }
    final user = response.user;
    final authSession = response.session;
    if (user == null || authSession == null) {
      throw const AuthException(
        'Sign-in did not return an authenticated session.',
      );
    }

    try {
      if (user.emailConfirmedAt == null) {
        throw const AuthException(
          'Verify your KIOT college email before signing in.',
        );
      }
      if (validateEmail(user.email ?? '') != null) {
        throw const AuthException(
          'This account must use a verified @kiot.ac.in email address.',
        );
      }
      final profile = await _sessionSource.loadProfile(user.id);

      if (operationEpoch != _authEpoch ||
          client.auth.currentUser?.id != user.id) {
        throw const AuthException(
          'Sign-in was superseded by a session change.',
        );
      }
      if (profile == null) {
        throw const AuthException(
          'Your account is not assigned to a KSCOS campus role.',
        );
      }

      final role = _parseRole(profile['role'] as String?);
      if (role != requestedRole) {
        throw const AuthException(
          'This account is not authorized for the selected portal.',
        );
      }

      _setSession(
        AuthenticatedUserSession(
          userId: user.id,
          email: user.email ?? email.trim(),
          fullName:
              profile['full_name'] as String? ?? user.email ?? 'Campus user',
          role: role,
          assignedShopId: profile['assigned_shop_id'] as String?,
          jwtToken: authSession.accessToken,
        ),
      );
      return _currentSession;
    } catch (_) {
      if (operationEpoch == _authEpoch) {
        await client.auth.signOut();
        _setSession(AuthenticatedUserSession.unauthenticated);
      }
      rethrow;
    }
  }

  /// Restores the current Supabase session and resolves its server-managed role.
  Future<AuthenticatedUserSession?> restoreSession() async {
    if (await _restoreDemoSession()) return _currentSession;
    if (!isConfigured) {
      _setSession(AuthenticatedUserSession.unauthenticated);
      return null;
    }
    final userId = _sessionSource.currentUserId;
    final email = _sessionSource.currentEmail;
    final accessToken = _sessionSource.currentAccessToken;
    if (userId == null || accessToken == null) {
      _setSession(AuthenticatedUserSession.unauthenticated);
      return null;
    }
    if (!_sessionSource.currentEmailIsVerified ||
        validateEmail(email ?? '') != null) {
      _authEpoch++;
      _setSession(AuthenticatedUserSession.unauthenticated);
      await _sessionSource.signOut();
      return null;
    }

    final operationEpoch = _authEpoch;
    try {
      final profile = await _sessionSource.loadProfile(userId);
      if (operationEpoch != _authEpoch ||
          _sessionSource.currentUserId != userId ||
          _sessionSource.currentAccessToken != accessToken) {
        return null;
      }
      if (profile == null) {
        _setSession(AuthenticatedUserSession.unauthenticated);
        return null;
      }
      final role = _parseRole(profile['role'] as String?);
      _setSession(
        AuthenticatedUserSession(
          userId: userId,
          email: email ?? '',
          fullName: profile['full_name'] as String? ?? email ?? 'Campus user',
          role: role,
          assignedShopId: profile['assigned_shop_id'] as String?,
          jwtToken: accessToken,
        ),
      );
      return _currentSession;
    } catch (_) {
      if (operationEpoch == _authEpoch) {
        _setSession(AuthenticatedUserSession.unauthenticated);
      }
      return null;
    }
  }

  Future<void> updatePassword(String password) async {
    final passwordIssue = validatePassword(password);
    if (passwordIssue != null) throw ArgumentError(passwordIssue);
    if (!isConfigured || Supabase.instance.client.auth.currentUser == null) {
      throw StateError('Sign in before changing your password.');
    }
    await Supabase.instance.client.auth.updateUser(
      UserAttributes(password: password),
    );
  }

  Future<void> sendPasswordRecovery(String email) async {
    final emailIssue = validateEmail(email);
    if (emailIssue != null) throw ArgumentError(emailIssue);
    if (!isConfigured) {
      throw StateError(SupabaseBackendRuntime.status.message);
    }
    await Supabase.instance.client.auth.resetPasswordForEmail(
      normalizeEmail(email),
      redirectTo: passwordRecoveryRedirectUri,
    );
  }

  Future<void> resendSignupVerification(String email) async {
    final emailIssue = validateEmail(email);
    if (emailIssue != null) throw ArgumentError(emailIssue);
    if (!isConfigured) {
      throw StateError(SupabaseBackendRuntime.status.message);
    }
    await Supabase.instance.client.auth.resend(
      type: OtpType.signup,
      email: normalizeEmail(email),
      emailRedirectTo: emailVerificationRedirectUri,
    );
  }

  static String signUpErrorMessage(Object error) {
    if (error is StateError || error is ArgumentError) {
      return signInErrorMessage(error);
    }
    final message = error.toString().toLowerCase();
    if (message.contains('already registered') ||
        message.contains('user already exists') ||
        message.contains('email_exists')) {
      return 'This email may already have an account. Sign in or use password recovery.';
    }
    if (message.contains('email rate limit') ||
        message.contains('over_email_send_rate_limit')) {
      return 'Too many verification emails were requested. Wait a few minutes and try again.';
    }
    return 'Could not create the account. Check your details and try again.';
  }

  Future<void> _signOutExistingBackendSessionLocally() async {
    if (!isConfigured || _sessionSource.currentUserId == null) return;
    final source = _sessionSource;
    if (source is LocalAuthSessionSource) {
      await (source as LocalAuthSessionSource).signOutLocally();
    } else {
      // Test and alternate session sources can only expose their existing
      // sign-out operation. The production Supabase source always takes the
      // explicitly local, non-network path above.
      await source.signOut();
    }
  }

  Future<void> startDemoStudent(String email) async {
    if (!DemoAuthConfiguration.enabled) {
      throw StateError('Student demo access is disabled for this build.');
    }
    final emailIssue = validateEmail(email);
    if (emailIssue != null) throw ArgumentError(emailIssue);
    final normalizedEmail = normalizeEmail(email);

    await _signOutExistingBackendSessionLocally();
    await _clearDemoSession();
    final now = DateTime.now();
    await _preferences?.setString(_demoEmailKey, normalizedEmail);
    await _preferences?.setInt(_demoCreatedAtKey, now.millisecondsSinceEpoch);
    _scheduleDemoExpiry(demoSessionLifetime);
    _authEpoch++;
    _setSession(
      AuthenticatedUserSession(
        userId: 'demo-student:$normalizedEmail',
        email: normalizedEmail,
        fullName: 'Demo Student',
        role: UserRole.student,
        jwtToken: '',
        isDemo: true,
      ),
    );
  }

  Future<bool> _restoreDemoSession() async {
    if (!DemoAuthConfiguration.enabled || _preferences == null) return false;
    final email = _preferences.getString(_demoEmailKey);
    final createdAt = _preferences.getInt(_demoCreatedAtKey);
    if (email == null || createdAt == null) return false;
    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(createdAt),
    );
    if (age.isNegative ||
        age > demoSessionLifetime ||
        validateEmail(email) != null) {
      await _clearDemoSession();
      return false;
    }
    await _signOutExistingBackendSessionLocally();
    _scheduleDemoExpiry(demoSessionLifetime - age);
    _setSession(
      AuthenticatedUserSession(
        userId: 'demo-student:$email',
        email: normalizeEmail(email),
        fullName: 'Demo Student',
        role: UserRole.student,
        jwtToken: '',
        isDemo: true,
      ),
    );
    return true;
  }

  void _scheduleDemoExpiry(Duration remaining) {
    _demoExpiryTimer?.cancel();
    _demoExpiryTimer = Timer(remaining, () async {
      await _clearDemoSession();
      _authEpoch++;
      _setSession(AuthenticatedUserSession.unauthenticated);
    });
  }

  Future<void> _clearDemoSession() async {
    _demoExpiryTimer?.cancel();
    _demoExpiryTimer = null;
    await _preferences?.remove(_demoEmailKey);
    await _preferences?.remove(_demoCreatedAtKey);
  }

  Future<void> logout() async {
    _authEpoch++;
    await _clearDemoSession();
    _setSession(AuthenticatedUserSession.unauthenticated);
    if (isConfigured) {
      await _sessionSource.signOut();
    }
  }

  bool hasRolePermission(UserRole requiredRole) =>
      _currentSession.isAuthenticated && _currentSession.role == requiredRole;

  static UserRole _parseRole(String? role) {
    switch (role) {
      case 'student':
        return UserRole.student;
      case 'shop_owner':
        return UserRole.shopOwner;
      case 'shop_employee':
      case 'staff':
        return UserRole.shopEmployee;
      case 'delivery_partner':
        return UserRole.deliveryPartner;
      case 'admin':
        return UserRole.admin;
      default:
        throw const AuthException('Your campus role is not configured.');
    }
  }
}

final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  final service = SupabaseAuthService(
    preferences: ref.watch(sharedPreferencesProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final authenticatedUserSessionProvider = Provider<AuthenticatedUserSession>((
  ref,
) {
  return ref.watch(supabaseAuthServiceProvider).currentSession;
});
