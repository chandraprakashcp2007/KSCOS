import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/cart_state.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';
import 'package:kscos_canteen/shared/repositories/cart_persistence.dart';
import 'package:kscos_canteen/shared/repositories/mock_campus_repository.dart';

class MemoryCartPersistence implements CartPersistence {
  CartState? stored;
  Completer<CartState?>? loadCompleter;
  bool failSave = false;
  int saveCount = 0;
  int clearCount = 0;

  @override
  Future<CartState?> load() => loadCompleter?.future ?? Future.value(stored);

  @override
  Future<void> save(CartState state) async {
    if (failSave) throw StateError('disk unavailable');
    saveCount++;
    stored = state;
  }

  @override
  Future<void> clear() async {
    clearCount++;
    stored = null;
  }
}

void main() {
  final item = MockCampusRepository.instance.menuItems.first;

  test('cart serialization preserves shop, option, quantity and retry key', () {
    final original = CartState(
      activeShopId: item.shopId,
      activeShopName: 'Main Food Court',
      items: [CartItem(item: item, quantity: 2, selectedOption: 'Large')],
      checkoutIdempotencyKey: 'retry-key',
    );

    final decoded = CartState.fromMap(original.toMap());
    expect(decoded.activeShopId, original.activeShopId);
    expect(decoded.items.single.quantity, 2);
    expect(decoded.items.single.selectedOption, 'Large');
    expect(decoded.items.single.item.price, item.price);
    expect(decoded.checkoutIdempotencyKey, 'retry-key');
  });

  test(
    'delayed restore never overwrites cart edits made after startup',
    () async {
      final persistence = MemoryCartPersistence()
        ..loadCompleter = Completer<CartState?>()
        ..stored = CartState(
          activeShopId: item.shopId,
          activeShopName: 'Stale shop name',
          items: [CartItem(item: item, quantity: 1)],
          checkoutIdempotencyKey: 'stale-key',
        );
      final container = ProviderContainer(
        overrides: [cartPersistenceProvider.overrideWithValue(persistence)],
      );
      addTearDown(container.dispose);

      final cart = container.read(cartProvider.notifier);
      expect(cart.addItem(item, 'Current shop name', quantity: 3), isTrue);
      persistence.loadCompleter!.complete(persistence.stored);
      await cart.restoreCompletion;
      await cart.flushPersistence();

      final current = container.read(cartProvider);
      expect(current.activeShopName, 'Current shop name');
      expect(current.items.single.quantity, 3);
      expect(current.checkoutIdempotencyKey, isNot('stale-key'));
      expect(persistence.stored, current);
    },
  );

  test('clear persists and failed writes can be retried', () async {
    final persistence = MemoryCartPersistence()..failSave = true;
    final container = ProviderContainer(
      overrides: [cartPersistenceProvider.overrideWithValue(persistence)],
    );
    addTearDown(container.dispose);
    final cart = container.read(cartProvider.notifier);
    await cart.restoreCompletion;

    expect(cart.addItem(item, 'Main Food Court'), isTrue);
    await cart.flushPersistence();
    expect(cart.persistenceError, isA<StateError>());

    persistence.failSave = false;
    await cart.retryPersistence();
    expect(cart.persistenceError, isNull);
    expect(persistence.stored?.items.single.quantity, 1);

    cart.clearCart();
    await cart.flushPersistence();
    expect(persistence.stored, isNull);
    expect(persistence.clearCount, 1);
  });

  test('restored cart rejects corrupt quantities and cross-shop lines', () {
    final state = CartState(
      activeShopId: item.shopId,
      activeShopName: 'Main Food Court',
      items: [CartItem(item: item, quantity: 1)],
    );
    final invalidQuantity = state.toMap();
    final line = Map<String, dynamic>.from(
      (invalidQuantity['items'] as List).single as Map,
    )..['quantity'] = 100;
    invalidQuantity['items'] = [line];
    expect(() => CartState.fromMap(invalidQuantity), throwsFormatException);

    final foreignLine = state.toMap();
    final foreign = MenuItem(
      id: 'foreign-item',
      shopId: 'another-shop',
      name: 'Foreign item',
      description: '',
      price: 1,
      category: 'Test',
      imageUrl: '',
    );
    foreignLine['items'] = [
      CartItem(item: foreign, quantity: 1).toPersistenceMap(),
    ];
    expect(() => CartState.fromMap(foreignLine), throwsFormatException);

    final noRetryKey = state.toMap()..['checkout_idempotency_key'] = null;
    expect(() => CartState.fromMap(noRetryKey), throwsFormatException);
  });
}

extension on CartItem {
  Map<String, Object?> toPersistenceMap() => {
    'quantity': quantity,
    'item': {
      'id': item.id,
      'shop_id': item.shopId,
      'name': item.name,
      'description': item.description,
      'price': item.price,
      'category': item.category,
      'image_url': item.imageUrl,
      'is_veg': item.isVeg,
      'is_available': item.isAvailable,
      'preparation_time_minutes': item.preparationTimeMinutes,
      'rating': item.rating,
    },
  };
}
