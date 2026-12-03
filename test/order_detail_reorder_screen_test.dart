import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kscos_canteen/features/orders/order_tracking_screen.dart';
import 'package:kscos_canteen/core/services/student_demo_service.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/features/orders/reorder_workflow.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/cart_state.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';
import 'package:kscos_canteen/shared/repositories/cart_persistence.dart';
import 'package:kscos_canteen/shared/repositories/supabase_campus_repository.dart';

void main() {
  testWidgets('demo order details never claim shop or server confirmation', (
    tester,
  ) async {
    final demoOrder = _order(
      'DEMO-1',
      status: OrderStatus.pendingAcceptance,
    ).copyWith(paymentStatus: 'demo', paymentMethod: 'demo_simulation');
    final auth = _DemoAuthService();
    addTearDown(auth.dispose);
    final router = GoRouter(
      initialLocation: '/orders',
      routes: [
        GoRoute(
          path: '/orders',
          builder: (_, _) => const OrderTrackingScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseAuthServiceProvider.overrideWithValue(auth),
          studentDemoOrdersProvider.overrideWith(
            () => _DemoOrdersNotifier(demoOrder),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DEMO ORDER SIMULATION'), findsOneWidget);
    expect(find.text('Local sample status: Waiting for Shop'), findsOneWidget);
    expect(find.textContaining('No shop was notified'), findsOneWidget);
    expect(find.textContaining('Latest confirmed status'), findsNothing);
    expect(find.textContaining('DEMO SIMULATION · not paid'), findsOneWidget);
    expect(
      find.byTooltip('Counter purchase history and identity QR'),
      findsNothing,
    );
  });

  testWidgets('order deep link shows only the requested authoritative order', (
    tester,
  ) async {
    final order = _order('owned-order');
    await _pumpOrderScreen(tester, _FakeCampusRepository([order]), order.id);
    await tester.pumpAndSettle();

    expect(find.text('#owned-order'), findsOneWidget);
    expect(find.text('Shop A'), findsOneWidget);
    expect(
      find.textContaining('Latest confirmed status: Completed'),
      findsOneWidget,
    );
    await _scrollOrderToItems(tester);
    expect(find.text('2x item-1'), findsOneWidget);
  });

  testWidgets('pull to refresh replaces the order with latest server status', (
    tester,
  ) async {
    final initial = _order('refresh-order');
    final latest = _order('refresh-order', status: OrderStatus.preparing);
    final repository = _FakeCampusRepository(
      [initial],
      orderResponses: [
        [initial],
        [latest],
      ],
    );
    await _pumpOrderScreen(tester, repository, initial.id);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Latest confirmed status: Completed'),
      findsOneWidget,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, 700));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Latest confirmed status: Preparing'),
      findsOneWidget,
    );
    expect(repository.fetchCount, 2);
  });

  testWidgets(
    'refresh failure preserves last confirmed order and retry recovers',
    (tester) async {
      final initial = _order('retry-order');
      final latest = _order('retry-order', status: OrderStatus.preparing);
      final repository = _FakeCampusRepository(
        [initial],
        fetchOrdersOnCall: (call) async {
          if (call == 2) throw StateError('offline');
          return call == 1 ? [initial] : [latest];
        },
      );
      await _pumpOrderScreen(tester, repository, initial.id);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, 700));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Latest confirmed status: Completed'),
        findsOneWidget,
      );
      expect(find.text('Showing last confirmed order data'), findsOneWidget);

      await tester.tap(find.byTooltip('Retry now'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Latest confirmed status: Preparing'),
        findsOneWidget,
      );
      expect(find.text('Showing last confirmed order data'), findsNothing);
    },
  );

  testWidgets(
    'order details do not treat an offline local order as confirmed',
    (tester) async {
      await _pumpOrderScreen(
        tester,
        _FakeCampusRepository(const []),
        'local-only-order',
        localOrder: _order('local-only-order'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order unavailable'), findsOneWidget);
      expect(find.text('#local-only-order'), findsNothing);
    },
  );

  testWidgets('missing or inaccessible order uses a non-disclosing state', (
    tester,
  ) async {
    await _pumpOrderScreen(
      tester,
      _FakeCampusRepository([_order('another-students-order')]),
      'not-owned',
    );
    await tester.pumpAndSettle();

    expect(find.text('Order unavailable'), findsOneWidget);
    expect(
      find.text('This order is unavailable for this account.'),
      findsOneWidget,
    );
    expect(find.text('#another-students-order'), findsNothing);
  });

  testWidgets(
    'reorder uses fresh prices and requires explicit unavailable removal',
    (tester) async {
      final order = _order('completed-order');
      final repo = _FakeCampusRepository(
        [order],
        catalog: [_menu('item-1', price: 14)],
      );
      final container = ProviderContainer(
        overrides: [
          supabaseCampusRepositoryProvider.overrideWithValue(repo),
          cartPersistenceProvider.overrideWithValue(_MemoryCart()),
        ],
      );
      addTearDown(container.dispose);
      final router = GoRouter(
        initialLocation: '/orders',
        routes: [
          GoRoute(
            path: '/orders',
            builder: (_, _) =>
                const OrderTrackingScreen(orderId: 'completed-order'),
          ),
          GoRoute(
            path: '/orders/reorder-review',
            builder: (context, state) =>
                ReorderReviewScreen(plan: state.extra as ReorderReviewPlan),
          ),
          GoRoute(
            path: '/checkout',
            builder: (_, _) =>
                const Scaffold(body: Text('Checkout destination')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await _scrollOrderToItems(tester);

      await tester.tap(find.text('REORDER ITEMS'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Current price ₹14.00'), findsOneWidget);
      expect(find.text('No longer in this shop catalog.'), findsOneWidget);
      expect(find.text('Remove unavailable items to continue'), findsOneWidget);
      expect(container.read(cartProvider).items, isEmpty);

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add 1 item(s) and open checkout'));
      await tester.pumpAndSettle();

      expect(find.text('Checkout destination'), findsOneWidget);
      expect(container.read(cartProvider).items.single.item.price, 14);
    },
  );
}

Future<void> _scrollOrderToItems(WidgetTester tester) async {
  final list = find.byType(ListView).last;
  for (var attempt = 0; attempt < 5; attempt++) {
    await tester.drag(list, const Offset(0, -700));
    await tester.pumpAndSettle();
  }
}

Future<void> _pumpOrderScreen(
  WidgetTester tester,
  _FakeCampusRepository repository,
  String orderId, {
  Order? localOrder,
}) async {
  final router = GoRouter(
    initialLocation: '/orders',
    routes: [
      GoRoute(
        path: '/orders',
        builder: (_, _) => OrderTrackingScreen(orderId: orderId),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        supabaseCampusRepositoryProvider.overrideWithValue(repository),
        if (localOrder != null)
          ordersProvider.overrideWith(() => _LocalOrdersNotifier(localOrder)),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
}

Order _order(String id, {OrderStatus status = OrderStatus.completed}) => Order(
  id: id,
  shopId: 'shop-a',
  shopName: 'Shop A',
  studentId: 'student-a',
  studentName: 'Student A',
  items: [
    CartItem(item: _menu('item-1', price: 10), quantity: 2),
    CartItem(item: _menu('missing', price: 5), quantity: 1),
  ],
  totalAmount: 25,
  status: status,
  createdAt: DateTime.utc(2026, 1, 1),
  pickupToken: '',
);

MenuItem _menu(String id, {required double price}) => MenuItem(
  id: id,
  shopId: 'shop-a',
  name: id,
  description: '',
  price: price,
  category: 'Food',
  imageUrl: '',
);

class _FakeCampusRepository extends SupabaseCampusRepository {
  _FakeCampusRepository(
    this.orders, {
    this.catalog = const [],
    this.orderResponses,
    this.fetchOrdersOnCall,
  });

  final List<Order> orders;
  final List<MenuItem> catalog;
  final List<List<Order>>? orderResponses;
  final Future<List<Order>> Function(int call)? fetchOrdersOnCall;
  int fetchCount = 0;

  @override
  bool get isSupabaseInitialized => true;

  @override
  Future<List<Order>> fetchOrdersForStudent() async {
    fetchCount++;
    final loader = fetchOrdersOnCall;
    if (loader != null) return loader(fetchCount);
    final responses = orderResponses;
    if (responses == null || responses.isEmpty) return orders;
    final index = (fetchCount - 1).clamp(0, responses.length - 1).toInt();
    return responses[index];
  }

  @override
  Future<List<MenuItem>> fetchMenuItemsForShop(String shopId) async {
    return catalog;
  }
}

class _DemoAuthService extends SupabaseAuthService {
  _DemoAuthService();

  @override
  AuthenticatedUserSession get currentSession => const AuthenticatedUserSession(
    userId: 'student-a',
    email: 'student@kiot.ac.in',
    fullName: 'Demo Student',
    role: UserRole.student,
    jwtToken: '',
    isDemo: true,
  );

  @override
  bool get isConfigured => false;
}

class _DemoOrdersNotifier extends StudentDemoOrderStore {
  _DemoOrdersNotifier(this.order);

  final Order order;

  @override
  List<Order> build() => [order];
}

class _LocalOrdersNotifier extends OrdersNotifier {
  _LocalOrdersNotifier(this.order);

  final Order order;

  @override
  List<Order> build() => [order];
}

class _MemoryCart implements CartPersistence {
  CartState? saved;

  @override
  Future<CartState?> load() async => saved;

  @override
  Future<void> save(CartState state) async {
    saved = state;
  }

  @override
  Future<void> clear() async {
    saved = null;
  }
}
