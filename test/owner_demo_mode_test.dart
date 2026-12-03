import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/features/auth/login_screen.dart';
import 'package:kscos_canteen/features/owner/owner_dashboard_screen.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/services/owner_demo_service.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';

void main() {
  group('owner local demo access policy', () {
    test('is disabled by default when build opt-in is false', () {
      expect(
        OwnerDemoMode.isEnabled(releaseMode: false, buildOptIn: false),
        isFalse,
      );
    });

    test('never enables an owner demo authentication session', () {
      expect(
        OwnerDemoMode.isEnabled(releaseMode: false, buildOptIn: true),
        isFalse,
      );
      expect(
        OwnerDemoMode.isEnabled(releaseMode: true, buildOptIn: true),
        isFalse,
      );
      expect(OwnerDemoMode.enabled, isFalse);
    });
  });

  if (!OwnerDemoMode.enabled) {
    test('cannot start a demo session when the build flag is absent', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        () => container.read(ownerDemoSessionProvider.notifier).start(),
        throwsStateError,
      );
      expect(container.read(ownerDemoSessionProvider), isNull);
    });
  }

  if (OwnerDemoMode.enabled) {
    testWidgets(
      'owner demo login accepts a non-empty password without a real account',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/login/owner',
          routes: [
            GoRoute(
              path: '/login/owner',
              builder: (context, state) =>
                  const RoleLoginScreen(targetRole: UserRole.shopOwner),
            ),
            GoRoute(
              path: '/owner',
              builder: (context, state) => const OwnerDashboardScreen(),
            ),
          ],
        );
        addTearDown(router.dispose);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('LOCAL DEMO MODE · NOT SECURE'), findsOneWidget);
        await tester.enterText(find.byType(TextField).at(1), 'x');
        final enterButton = find.text('AUTHENTICATE & ENTER');
        await tester.ensureVisible(enterButton);
        await tester.tap(enterButton);
        await tester.pumpAndSettle();

        expect(find.text('STALL OWNER & STAFF PORTAL'), findsOneWidget);
        expect(
          find.text('LOCAL DEMO MODE · NOT SECURE · DATA RESETS ON LOGOUT'),
          findsOneWidget,
        );
        expect(find.text('ORDER #DEMO-1042'), findsOneWidget);
        expect(find.text('CATALOG & STOCK'), findsOneWidget);
        expect(container.read(ownerDemoSessionProvider)?.isDemo, isTrue);
        expect(
          container
              .read(supabaseAuthServiceProvider)
              .currentSession
              .isAuthenticated,
          isFalse,
        );
        expect(
          find.text(
            'Sign-in failed. Check your credentials and assigned campus role.',
          ),
          findsNothing,
        );
      },
    );
  }

  group('isolated owner demo store', () {
    test('seeds local shop data and resets it on logout', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final store = container.read(ownerDemoStoreProvider.notifier);

      store.start('shop_main_food_court');
      final seeded = container.read(ownerDemoStoreProvider);
      expect(seeded.items, isNotEmpty);
      expect(seeded.orders, isNotEmpty);
      expect(seeded.shopId, 'shop_main_food_court');

      store.reset();
      final reset = container.read(ownerDemoStoreProvider);
      expect(reset.items, isEmpty);
      expect(reset.orders, isEmpty);
      expect(reset.shopId, isNull);
    });

    test('counter sales update only the local demo revenue and stock', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final store = container.read(ownerDemoStoreProvider.notifier);
      store.start('shop_main_food_court');
      final initial = container.read(ownerDemoStoreProvider);
      final item = initial.items.first;
      final startingStock = initial.stockByItemId[item.id]!;

      store.recordCounterSale([CartItem(item: item, quantity: 2)]);

      final updated = container.read(ownerDemoStoreProvider);
      expect(updated.counterSales, item.price * 2);
      expect(updated.stockByItemId[item.id], startingStock - 2);
    });

    test('demo POS refuses quantities above local stock', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final store = container.read(ownerDemoStoreProvider.notifier);
      store.start('shop_main_food_court');
      final initial = container.read(ownerDemoStoreProvider);
      final item = initial.items.first;
      final stock = initial.stockByItemId[item.id]!;

      expect(
        store.recordCounterSale([CartItem(item: item, quantity: stock + 1)]),
        isFalse,
      );
      final unchanged = container.read(ownerDemoStoreProvider);
      expect(unchanged.counterSales, 0);
      expect(unchanged.stockByItemId[item.id], stock);
    });

    test('demo order and inventory edits stay in the local store', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final store = container.read(ownerDemoStoreProvider.notifier);
      store.start('shop_main_food_court');
      final initial = container.read(ownerDemoStoreProvider);
      final pending = initial.orders.firstWhere(
        (order) => order.status.name == 'pendingAcceptance',
      );
      final firstItem = initial.items.first;

      store.decideOrder(pending.id, accept: true);
      store.setAvailability(firstItem.id, false);

      final updated = container.read(ownerDemoStoreProvider);
      expect(
        updated.orders
            .firstWhere((order) => order.id == pending.id)
            .status
            .name,
        'accepted',
      );
      expect(
        updated.items.firstWhere((item) => item.id == firstItem.id).isAvailable,
        isFalse,
      );
    });
  });
}
