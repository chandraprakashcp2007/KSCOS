import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/cart_state.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';
import 'package:kscos_canteen/shared/repositories/cart_persistence.dart';

void main() {
  test('atomic batch merges compatible lines and commits once', () async {
    final persistence = _MemoryCart();
    final container = ProviderContainer(
      overrides: [cartPersistenceProvider.overrideWithValue(persistence)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(cartProvider.notifier);
    await notifier.restoreCompletion;

    final result = notifier.addItemsAtomically([
      _line('one', quantity: 2),
      _line('one', quantity: 3),
      _line('two', quantity: 1),
    ], 'Shop A');
    await notifier.flushPersistence();

    expect(result, isTrue);
    expect(container.read(cartProvider).items.map((line) => line.quantity), [
      5,
      1,
    ]);
    expect(persistence.saveCount, 1);
  });

  test(
    'invalid batches and cross-shop batches preserve existing cart',
    () async {
      final persistence = _MemoryCart();
      final container = ProviderContainer(
        overrides: [cartPersistenceProvider.overrideWithValue(persistence)],
      );
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);
      await notifier.restoreCompletion;
      expect(
        notifier.addItemsAtomically([_line('original')], 'Shop A'),
        isTrue,
      );
      await notifier.flushPersistence();
      final before = container.read(cartProvider);

      expect(
        notifier.addItemsAtomically([
          _line('valid'),
          _line('unavailable', available: false),
        ], 'Shop A'),
        isFalse,
      );
      expect(
        notifier.addItemsAtomically([
          _line('other', shopId: 'shop-b'),
        ], 'Shop B'),
        isFalse,
      );
      expect(container.read(cartProvider), before);
    },
  );

  test(
    'quantity overflow rejects batch without changing existing lines',
    () async {
      final container = ProviderContainer(
        overrides: [cartPersistenceProvider.overrideWithValue(_MemoryCart())],
      );
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);
      await notifier.restoreCompletion;
      notifier.addItemsAtomically([_line('same', quantity: 98)], 'Shop A');
      await notifier.flushPersistence();
      final before = container.read(cartProvider);

      expect(
        notifier.addItemsAtomically([_line('same', quantity: 2)], 'Shop A'),
        isFalse,
      );
      expect(container.read(cartProvider), before);
    },
  );
}

CartItem _line(
  String id, {
  int quantity = 1,
  bool available = true,
  String shopId = 'shop-a',
}) => CartItem(
  item: MenuItem(
    id: id,
    shopId: shopId,
    name: id,
    description: '',
    price: 1,
    category: 'Food',
    imageUrl: '',
    isAvailable: available,
  ),
  quantity: quantity,
);

class _MemoryCart implements CartPersistence {
  CartState? state;
  int saveCount = 0;

  @override
  Future<CartState?> load() async => state;

  @override
  Future<void> save(CartState value) async {
    state = value;
    saveCount++;
  }

  @override
  Future<void> clear() async {
    state = null;
  }
}
