import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/core/services/supabase_backend_configuration.dart';
import 'package:kscos_canteen/core/services/demo_auth_configuration.dart';
import 'package:kscos_canteen/core/services/app_preferences_service.dart';
import 'package:kscos_canteen/features/auth/login_screen.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  testWidgets(
    'student demo login validates KIOT email then enters the student app',
    (tester) async {
      expect(DemoAuthConfiguration.enabled, DemoAuthConfiguration.buildOptIn);
      if (!DemoAuthConfiguration.enabled) return;
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final auth = SupabaseAuthService(
        sessionSource: _UnconfiguredSessionSource(),
        preferences: preferences,
      );
      addTearDown(auth.dispose);
      final router = GoRouter(
        initialLocation: '/login',
        routes: [
          GoRoute(
            path: '/login',
            builder: (_, _) =>
                const RoleLoginScreen(targetRole: UserRole.student),
          ),
          GoRoute(
            path: '/student',
            builder: (_, _) =>
                const Scaffold(body: Text('Student demo landing')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseAuthServiceProvider.overrideWithValue(auth),
            supabaseBackendStatusProvider.overrideWithValue(
              SupabaseBackendStatus.initializationFailed,
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('STUDENT TEST ACCESS'), findsOneWidget);
      expect(
        find.textContaining('Supabase could not initialize'),
        findsNothing,
      );
      expect(find.textContaining('local sample data only'), findsOneWidget);
      expect(find.text('DEMO MODE'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'student@gmail.com');
      await tester.ensureVisible(find.text('EXPLORE STUDENT DEMO'));
      await tester.tap(find.text('EXPLORE STUDENT DEMO'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Use your KIOT college email ending'),
        findsOneWidget,
      );
      expect(find.text('Student demo landing'), findsNothing);

      await tester.enterText(
        find.byType(TextField).first,
        ' Student@KIOT.AC.IN ',
      );
      await tester.ensureVisible(find.text('EXPLORE STUDENT DEMO'));
      await tester.tap(find.text('EXPLORE STUDENT DEMO'));
      await tester.pumpAndSettle();
      expect(find.text('Student demo landing'), findsOneWidget);
      expect(auth.currentSession.role, UserRole.student);
      expect(auth.currentSession.isDemo, isTrue);
    },
  );
}

class _UnconfiguredSessionSource implements AuthSessionSource {
  @override
  Stream<bool> get authEvents => const Stream<bool>.empty();

  @override
  String? get currentAccessToken => null;

  @override
  String? get currentEmail => null;

  @override
  bool get currentEmailIsVerified => false;

  @override
  String? get currentUserId => null;

  @override
  bool get isConfigured => false;

  @override
  Future<Map<String, dynamic>?> loadProfile(String userId) async => null;

  @override
  Future<void> signOut() async {}
}
