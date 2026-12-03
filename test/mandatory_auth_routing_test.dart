import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/core/router/app_router.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  testWidgets(
    'email callbacks open their public confirmation and reset routes',
    (tester) async {
      final auth = _FakeAuthService(null);
      final container = ProviderContainer(
        overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
      );
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      router.go(AppRoutes.emailVerified);
      await tester.pumpAndSettle();
      expect(find.text('Return to KSCOS'), findsOneWidget);

      router.go(AppRoutes.passwordRecovery);
      await tester.pumpAndSettle();
      expect(find.text('Choose a new password'), findsOneWidget);
      expect(find.text('CENTRAL CAMPUS ADMIN'), findsNothing);
    },
  );

  testWidgets(
    'protected dashboard stays hidden while session restoration is pending',
    (tester) async {
      final auth = _FakeAuthService(null)
        ..pendingRestore = Completer<AuthenticatedUserSession?>();
      final container = ProviderContainer(
        overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
      );
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      router.go(AppRoutes.adminDashboard);
      await tester.pump();
      expect(find.text('CENTRAL CAMPUS ADMIN'), findsNothing);

      auth.pendingRestore!.complete(null);
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.loginAdmin,
      );
      expect(find.text('CENTRAL CAMPUS ADMIN'), findsNothing);
    },
  );

  testWidgets(
    'logged-out deep links resolve to login before protected content',
    (tester) async {
      final auth = _FakeAuthService(null);
      final container = ProviderContainer(
        overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
      );
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      router.go('/orders/detail/private-order-id');
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.loginStudent,
      );
      expect(auth.restoreCount, greaterThan(0));
    },
  );

  testWidgets('wrong role cannot open admin and deep link routes', (
    tester,
  ) async {
    final auth = _FakeAuthService(_session(UserRole.shopOwner));
    final container = ProviderContainer(
      overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go(AppRoutes.adminDashboard);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.ownerDashboard,
    );

    router.go('/orders/detail/private-order-id');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.ownerDashboard,
    );
  });

  testWidgets('a server role change redirects away from a protected route', (
    tester,
  ) async {
    final auth = _FakeAuthService(_session(UserRole.shopOwner));
    final container = ProviderContainer(
      overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go(AppRoutes.ownerDashboard);
    await tester.pumpAndSettle();
    auth.changeRole(UserRole.student);
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.studentHome,
    );
    expect(find.text('CENTRAL CAMPUS ADMIN'), findsNothing);
  });

  testWidgets('session restoration failure routes to login', (tester) async {
    final auth = _FakeAuthService(null)
      ..restoreError = StateError('network failure');
    final container = ProviderContainer(
      overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go(AppRoutes.adminDashboard);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.loginAdmin,
    );
    expect(find.text('CENTRAL CAMPUS ADMIN'), findsNothing);
  });

  testWidgets('logout removes access from the active owner route', (
    tester,
  ) async {
    final auth = _FakeAuthService(_session(UserRole.shopOwner));
    final container = ProviderContainer(
      overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go(AppRoutes.ownerDashboard);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.ownerDashboard,
    );

    await auth.logout();
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      UserRole.shopOwner.loginRoutePath,
    );
  });

  testWidgets('session expiration refreshes the active protected route', (
    tester,
  ) async {
    final auth = _FakeAuthService(_session(UserRole.deliveryPartner));
    final container = ProviderContainer(
      overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go(AppRoutes.deliveryHome);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.deliveryHome,
    );

    auth.expire();
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      UserRole.deliveryPartner.loginRoutePath,
    );
  });

  testWidgets('demo student session cannot enter privileged routes', (
    tester,
  ) async {
    final auth = _FakeAuthService(
      AuthenticatedUserSession(
        userId: 'demo-student:student@kiot.ac.in',
        email: 'student@kiot.ac.in',
        fullName: 'Demo Student',
        role: UserRole.student,
        jwtToken: '',
        isDemo: true,
      ),
    );
    final container = ProviderContainer(
      overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    for (final privilegedRoute in [
      AppRoutes.ownerDashboard,
      AppRoutes.deliveryHome,
      AppRoutes.adminDashboard,
    ]) {
      router.go(privilegedRoute);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.studentHome,
      );
    }
    router.go(AppRoutes.aiAssistantStory);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.aiAssistantStory,
    );
    expect(find.text('THE STORY OF KSCOS'), findsWidgets);
    expect(find.text('CENTRAL CAMPUS ADMIN'), findsNothing);
  });
}

AuthenticatedUserSession _session(UserRole role) => AuthenticatedUserSession(
  userId: 'user-1',
  email: 'user@example.invalid',
  fullName: 'Test User',
  role: role,
  assignedShopId: role == UserRole.shopOwner ? 'shop-1' : null,
  jwtToken: 'test-token',
);

class _FakeAuthService extends SupabaseAuthService {
  _FakeAuthService(this._session);
  AuthenticatedUserSession? _session;
  int restoreCount = 0;
  Completer<AuthenticatedUserSession?>? pendingRestore;
  Object? restoreError;

  @override
  bool get isConfigured => false;

  @override
  Future<AuthenticatedUserSession?> restoreSession() async {
    restoreCount++;
    final error = restoreError;
    if (error != null) throw error;
    final pending = pendingRestore;
    if (pending != null) return pending.future;
    return _session;
  }

  @override
  Future<void> logout() async => expire();

  void changeRole(UserRole role) {
    final current = _session;
    if (current == null) return;
    _session = AuthenticatedUserSession(
      userId: current.userId,
      email: current.email,
      fullName: current.fullName,
      role: role,
      assignedShopId: role == UserRole.shopOwner
          ? current.assignedShopId
          : null,
      jwtToken: current.jwtToken,
    );
    notifyListeners();
  }

  void expire() {
    _session = null;
    notifyListeners();
  }
}
