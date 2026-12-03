import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kscos_canteen/core/services/app_preferences_service.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/core/services/student_demo_service.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/cart_state.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';
import 'package:kscos_canteen/shared/repositories/cart_persistence.dart';

void main() {
  test(
    'demo cart uses a separate persistent key from a live student cart',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final demoContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          supabaseAuthServiceProvider.overrideWithValue(_DemoAuthService(true)),
        ],
      );
      addTearDown(demoContainer.dispose);
      final demoCart = demoContainer.read(
        cartPersistenceProvider,
      ) as SharedPreferencesCartPersistence;
      expect(demoCart.storageKey, 'kscos.student_demo_cart.v1');
      await demoCart.save(_demoCart());

      final liveContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          supabaseAuthServiceProvider.overrideWithValue(
            _DemoAuthService(false),
          ),
        ],
      );
      addTearDown(liveContainer.dispose);
      final liveCart = liveContainer.read(
        cartPersistenceProvider,
      ) as SharedPreferencesCartPersistence;
      expect(liveCart.storageKey, 'kscos.student_cart.v1');
      expect(await liveCart.load(), isNull);
      expect(await demoCart.load(), isNotNull);
    },
  );

  test('demo catalog isolates all five shops and their own products', () {
    const repository = StudentDemoRepository();
    expect(repository.shops, hasLength(5));
    for (final shop in repository.shops) {
      final products = repository.menuForShop(shop.id);
      expect(products, isNotEmpty, reason: shop.name);
      expect(products.every((item) => item.shopId == shop.id), isTrue);
    }
    expect(repository.menuForShop('deleted-shop'), isEmpty);
  });

  test('demo checkout creates a local unpaid order for the cart shop', () {
    const repository = StudentDemoRepository();
    final shop = repository.shops.first;
    final item = repository.menuForShop(shop.id).first;
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final order = container
        .read(studentDemoOrdersProvider.notifier)
        .createOrder(
          cart: CartState(
            activeShopId: shop.id,
            activeShopName: shop.name,
            items: [CartItem(item: item, quantity: 2)],
          ),
          studentId: 'demo-student:student@kiot.ac.in',
          studentName: 'Demo Student',
        );

    expect(order.id, startsWith('DEMO-'));
    expect(order.shopId, shop.id);
    expect(order.studentId, 'demo-student:student@kiot.ac.in');
    expect(order.totalAmount, item.price * 2 + 15);
    expect(order.paymentStatus, 'demo');
    expect(order.paymentMethod, 'demo_simulation');
    expect(order.status, OrderStatus.pendingAcceptance);
    expect(container.read(studentDemoOrdersProvider), contains(order));
  });

  test('demo checkout rejects a cart whose item belongs to another shop', () {
    const repository = StudentDemoRepository();
    final shops = repository.shops;
    final item = repository.menuForShop(shops.first.id).first;
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      () => container
          .read(studentDemoOrdersProvider.notifier)
          .createOrder(
            cart: CartState(
              activeShopId: shops.last.id,
              activeShopName: shops.last.name,
              items: [CartItem(item: item, quantity: 1)],
            ),
            studentId: 'demo-student:student@kiot.ac.in',
            studentName: 'Demo Student',
          ),
      throwsStateError,
    );
    expect(container.read(studentDemoOrdersProvider), isEmpty);
  });

  test('demo orders are cleared when the demo identity is reset', () {
    const repository = StudentDemoRepository();
    final shop = repository.shops.first;
    final item = repository.menuForShop(shop.id).first;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final store = container.read(studentDemoOrdersProvider.notifier);
    store.createOrder(
      cart: CartState(
        activeShopId: shop.id,
        activeShopName: shop.name,
        items: [CartItem(item: item, quantity: 1)],
      ),
      studentId: 'demo-student:student@kiot.ac.in',
      studentName: 'Demo Student',
    );

    store.reset();
    expect(container.read(studentDemoOrdersProvider), isEmpty);
  });
}

CartState _demoCart() {
  const repository = StudentDemoRepository();
  final shop = repository.shops.first;
  final item = repository.menuForShop(shop.id).first;
  return CartState(
    activeShopId: shop.id,
    activeShopName: shop.name,
    checkoutIdempotencyKey: 'demo-cart-test',
    items: [CartItem(item: item, quantity: 1)],
  );
}

class _DemoAuthService extends SupabaseAuthService {
  _DemoAuthService(bool isDemo)
    : _session = AuthenticatedUserSession(
        userId: isDemo ? 'demo-student:student@kiot.ac.in' : 'student-live',
        email: 'student@kiot.ac.in',
        fullName: isDemo ? 'Demo Student' : 'Student',
        role: UserRole.student,
        jwtToken: isDemo ? '' : 'live-token',
        isDemo: isDemo,
      );

  final AuthenticatedUserSession _session;

  @override
  AuthenticatedUserSession get currentSession => _session;

  @override
  bool get isConfigured => false;
}
