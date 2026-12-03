import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  test('a new service restores an existing persisted user session', () async {
    final source = _FakeAuthSessionSource()
      ..setSession('student-1', token: 'persisted-token');
    final firstService = SupabaseAuthService(sessionSource: source);
    expect((await firstService.restoreSession())?.userId, 'student-1');
    firstService.dispose();

    final restartedService = SupabaseAuthService(sessionSource: source);
    addTearDown(restartedService.dispose);
    final restored = await restartedService.restoreSession();
    expect(restored?.role, UserRole.student);
    expect(restored?.jwtToken, 'persisted-token');
  });

  test('restoration rejects unverified email sessions', () async {
    final source = _FakeAuthSessionSource()
      ..setSession('student-1', token: 'token')
      ..currentEmailIsVerified = false;
    final service = SupabaseAuthService(sessionSource: source);
    addTearDown(service.dispose);

    expect(await service.restoreSession(), isNull);
    expect(service.currentSession.isAuthenticated, isFalse);
    expect(source.currentUserId, isNull);
  });

  test('restoration rejects accounts outside the KIOT domain', () async {
    final source = _FakeAuthSessionSource()
      ..setSession('student-1', token: 'token');
    source.currentEmail = 'student@gmail.com';
    final service = SupabaseAuthService(sessionSource: source);
    addTearDown(service.dispose);

    expect(await service.restoreSession(), isNull);
    expect(service.currentSession.isAuthenticated, isFalse);
    expect(source.currentUserId, isNull);
  });

  test(
    'profile network failure fails closed without retaining identity',
    () async {
      final source = _FakeAuthSessionSource()
        ..setSession('student-1', token: 'token')
        ..profileLoader = (_) =>
            Future.error(TimeoutException('profile timeout'));
      final service = SupabaseAuthService(sessionSource: source);
      addTearDown(service.dispose);

      expect(await service.restoreSession(), isNull);
      expect(service.currentSession.isAuthenticated, isFalse);
    },
  );

  test('token refresh re-resolves the server role and access token', () async {
    final source = _FakeAuthSessionSource()
      ..setSession('owner-1', token: 'token-1', role: 'shop_owner');
    final service = SupabaseAuthService(sessionSource: source);
    addTearDown(service.dispose);
    service.attachAuthListener();
    await service.restoreSession();
    expect(service.currentSession.role, UserRole.shopOwner);

    final loaded = source.profileLoads.stream.first;
    source.setSession('owner-1', token: 'token-2', role: 'student');
    source.emitAuth(true);
    await loaded;
    await Future<void>.delayed(Duration.zero);

    expect(service.currentSession.role, UserRole.student);
    expect(service.currentSession.jwtToken, 'token-2');
  });

  test('expired session event clears the protected identity', () async {
    final source = _FakeAuthSessionSource()
      ..setSession('student-1', token: 'token');
    final service = SupabaseAuthService(sessionSource: source);
    addTearDown(service.dispose);
    service.attachAuthListener();
    await service.restoreSession();

    source.clearSession();
    source.emitAuth(false);
    await Future<void>.delayed(Duration.zero);

    expect(service.currentSession.isAuthenticated, isFalse);
  });

  test(
    'logout while profile lookup is pending cannot restore the user later',
    () async {
      final pendingProfile = Completer<Map<String, dynamic>?>();
      final source = _FakeAuthSessionSource()
        ..setSession('student-1', token: 'token')
        ..profileLoader = (_) => pendingProfile.future;
      final service = SupabaseAuthService(sessionSource: source);
      addTearDown(service.dispose);

      final restore = service.restoreSession();
      await Future<void>.delayed(Duration.zero);
      await service.logout();
      pendingProfile.complete(_profile('student'));
      expect(await restore, isNull);
      expect(service.currentSession.isAuthenticated, isFalse);
    },
  );

  test('rapid account switching discards a stale profile result', () async {
    final firstProfile = Completer<Map<String, dynamic>?>();
    final secondProfile = Completer<Map<String, dynamic>?>();
    final source = _FakeAuthSessionSource();
    source.profileLoader = (userId) =>
        userId == 'student-a' ? firstProfile.future : secondProfile.future;
    source.setSession('student-a', token: 'token-a');
    final service = SupabaseAuthService(sessionSource: source);
    addTearDown(service.dispose);

    final staleRestore = service.restoreSession();
    await Future<void>.delayed(Duration.zero);
    source.setSession('student-b', token: 'token-b', role: 'shop_owner');
    final currentRestore = service.restoreSession();
    secondProfile.complete(_profile('shop_owner'));
    expect((await currentRestore)?.userId, 'student-b');
    firstProfile.complete(_profile('student'));
    await staleRestore;

    expect(service.currentSession.userId, 'student-b');
    expect(service.currentSession.role, UserRole.shopOwner);
    expect(service.currentSession.jwtToken, 'token-b');
  });
}

Map<String, dynamic> _profile(String role) => {
  'role': role,
  'full_name': 'Test user',
  'assigned_shop_id': role == 'shop_owner' ? 'shop-1' : null,
};

class _FakeAuthSessionSource implements AuthSessionSource {
  final StreamController<bool> _authEvents = StreamController<bool>.broadcast();
  final StreamController<String> profileLoads =
      StreamController<String>.broadcast();
  @override
  String? currentUserId;
  @override
  String? currentEmail;
  @override
  bool currentEmailIsVerified = true;
  @override
  String? currentAccessToken;
  String role = 'student';
  Future<Map<String, dynamic>?> Function(String userId)? profileLoader;

  void setSession(
    String userId, {
    required String token,
    String role = 'student',
  }) {
    currentUserId = userId;
    currentEmail = '$userId@kiot.ac.in';
    currentEmailIsVerified = true;
    currentAccessToken = token;
    this.role = role;
  }

  void emitAuth(bool hasSession) => _authEvents.add(hasSession);

  void clearSession() {
    currentUserId = null;
    currentEmail = null;
    currentEmailIsVerified = false;
    currentAccessToken = null;
  }

  @override
  Stream<bool> get authEvents => _authEvents.stream;

  @override
  bool get isConfigured => true;

  @override
  Future<Map<String, dynamic>?> loadProfile(String userId) {
    profileLoads.add(userId);
    return profileLoader?.call(userId) ?? Future.value(_profile(role));
  }

  @override
  Future<void> signOut() async {
    clearSession();
    _authEvents.add(false);
  }
}
