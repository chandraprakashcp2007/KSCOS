import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kscos_canteen/core/services/demo_auth_configuration.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  group('demo build configuration', () {
    test('disabled unless explicitly enabled', () {
      expect(
        DemoAuthConfiguration.isEnabled(releaseMode: false, buildOptIn: false),
        isFalse,
      );
      expect(
        DemoAuthConfiguration.isEnabled(releaseMode: false, buildOptIn: true),
        isTrue,
      );
    });

    test('release builds cannot enable demo authentication', () {
      expect(
        DemoAuthConfiguration.isEnabled(releaseMode: true, buildOptIn: true),
        isFalse,
      );
    });
  });

  group('KIOT student demo identity', () {
    test('normalizes and validates KIOT email addresses', () {
      expect(SupabaseAuthService.validateEmail(' student@kiot.ac.in '), isNull);
      expect(
        SupabaseAuthService.normalizeEmail(' Student@KIOT.AC.IN '),
        'student@kiot.ac.in',
      );
      expect(SupabaseAuthService.validateEmail(''), isNotNull);
      expect(SupabaseAuthService.validateEmail('student'), isNotNull);
      expect(
        SupabaseAuthService.validateEmail('student@@kiot.ac.in'),
        isNotNull,
      );
      expect(
        SupabaseAuthService.validateEmail('student name@kiot.ac.in'),
        isNotNull,
      );
      expect(SupabaseAuthService.validateEmail('student@gmail.com'), isNotNull);
      expect(
        SupabaseAuthService.validateEmail('student@other.kiot.ac.in'),
        isNotNull,
      );
    });

    test('demo entry clears a stale Supabase session locally without network logout', () async {
      if (!DemoAuthConfiguration.enabled) return;
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final source = _OfflineConfiguredSessionSource();
      final service = SupabaseAuthService(
        sessionSource: source,
        preferences: preferences,
      );
      addTearDown(service.dispose);

      await service.startDemoStudent('student@kiot.ac.in');

      expect(source.localSignOutCount, 1);
      expect(source.remoteSignOutCount, 0);
      expect(service.currentSession.isDemo, isTrue);
      expect(service.currentSession.jwtToken, isEmpty);
    });

    test(
      'login persists a student-only session and logout clears it',
      () async {
        SharedPreferences.setMockInitialValues({});
        final preferences = await SharedPreferences.getInstance();
        final service = SupabaseAuthService(preferences: preferences);
        addTearDown(service.dispose);

        if (!DemoAuthConfiguration.enabled) {
          await expectLater(
            service.startDemoStudent('student@kiot.ac.in'),
            throwsStateError,
          );
          return;
        }

        await service.startDemoStudent(' Student@KIOT.AC.IN ');
        expect(service.currentSession.isAuthenticated, isTrue);
        expect(service.currentSession.isDemo, isTrue);
        expect(service.currentSession.email, 'student@kiot.ac.in');
        expect(service.currentSession.role, UserRole.student);
        expect(service.currentSession.jwtToken, isEmpty);
        expect(service.hasRolePermission(UserRole.student), isTrue);
        expect(service.hasRolePermission(UserRole.shopOwner), isFalse);
        expect(service.hasRolePermission(UserRole.admin), isFalse);
        expect(service.hasRolePermission(UserRole.deliveryPartner), isFalse);

        final restarted = SupabaseAuthService(preferences: preferences);
        addTearDown(restarted.dispose);
        expect((await restarted.restoreSession())?.isDemo, isTrue);
        expect(restarted.currentSession.email, 'student@kiot.ac.in');

        await restarted.logout();
        expect(restarted.currentSession.isAuthenticated, isFalse);
        expect(await restarted.restoreSession(), isNull);
      },
    );
  });
}

class _OfflineConfiguredSessionSource
    implements AuthSessionSource, LocalAuthSessionSource {
  int localSignOutCount = 0;
  int remoteSignOutCount = 0;
  String? _userId = 'existing-live-user';

  @override
  bool get isConfigured => true;

  @override
  String? get currentUserId => _userId;

  @override
  String? get currentEmail => 'student@kiot.ac.in';

  @override
  bool get currentEmailIsVerified => true;

  @override
  String? get currentAccessToken => 'existing-live-token';

  @override
  Stream<bool> get authEvents => const Stream<bool>.empty();

  @override
  Future<Map<String, dynamic>?> loadProfile(String userId) async => null;

  @override
  Future<void> signOut() async {
    remoteSignOutCount++;
    throw StateError('Network logout must not run for local demo entry.');
  }

  @override
  Future<void> signOutLocally() async {
    localSignOutCount++;
    _userId = null;
  }
}
