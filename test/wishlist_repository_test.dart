import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/repositories/wishlist_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'shared preferences round-trips item details and shop identity',
    () async {
      SharedPreferences.setMockInitialValues({});
      final persistence = SharedPreferencesWishlistPersistence();
      final item = _item('round-trip');
      await persistence.save([item]);

      final restored = await persistence.load();
      expect(restored.single.id, item.id);
      expect(restored.single.shopId, item.shopId);
      expect(restored.single.price, item.price);
      expect(restored.single.isAvailable, item.isAvailable);
    },
  );

  test('restores saved items and persists additions', () async {
    final persistence = _MemoryWishlist([_item('saved')]);
    final container = _container(persistence);
    addTearDown(container.dispose);

    expect((await container.read(wishlistProvider.future)).single.id, 'saved');
    await container.read(wishlistProvider.notifier).toggle(_item('new'));

    expect(
      container.read(wishlistProvider).requireValue.map((item) => item.id),
      ['saved', 'new'],
    );
    expect(persistence.items.map((item) => item.id), ['saved', 'new']);
  });

  test('serializes rapid toggles without losing updates', () async {
    final persistence = _MemoryWishlist();
    final container = _container(persistence);
    addTearDown(container.dispose);
    await container.read(wishlistProvider.future);

    await Future.wait([
      container.read(wishlistProvider.notifier).toggle(_item('one')),
      container.read(wishlistProvider.notifier).toggle(_item('two')),
    ]);

    expect(
      container
          .read(wishlistProvider)
          .requireValue
          .map((item) => item.id)
          .toSet(),
      {'one', 'two'},
    );
  });

  test('toggle is idempotent and remove and clear persist', () async {
    final persistence = _MemoryWishlist();
    final container = _container(persistence);
    addTearDown(container.dispose);
    await container.read(wishlistProvider.future);
    final notifier = container.read(wishlistProvider.notifier);

    await notifier.toggle(_item('one'));
    await notifier.toggle(_item('one'));
    expect(container.read(wishlistProvider).requireValue, isEmpty);

    await notifier.toggle(_item('one'));
    await notifier.toggle(_item('two'));
    await notifier.remove('one');
    expect(container.read(wishlistProvider).requireValue.map((e) => e.id), [
      'two',
    ]);

    await notifier.clear();
    expect(container.read(wishlistProvider).requireValue, isEmpty);
    expect(persistence.items, isEmpty);
  });

  test(
    'a persistence failure leaves current state intact and can be retried',
    () async {
      final persistence = _MemoryWishlist([_item('saved')]);
      final container = _container(persistence);
      addTearDown(container.dispose);
      await container.read(wishlistProvider.future);
      persistence.failNextSave = true;

      await expectLater(
        container.read(wishlistProvider.notifier).toggle(_item('new')),
        throwsStateError,
      );
      expect(
        container.read(wishlistProvider).requireValue.map((item) => item.id),
        ['saved'],
      );

      await container.read(wishlistProvider.notifier).toggle(_item('new'));
      expect(
        container.read(wishlistProvider).requireValue.map((item) => item.id),
        ['saved', 'new'],
      );
    },
  );
}

ProviderContainer _container(_MemoryWishlist persistence) => ProviderContainer(
  overrides: [wishlistPersistenceProvider.overrideWithValue(persistence)],
);

MenuItem _item(String id) => MenuItem(
  id: id,
  shopId: 'shop-a',
  name: 'Product $id',
  description: 'Description',
  price: 42,
  category: 'Food',
  imageUrl: '',
);

class _MemoryWishlist implements WishlistPersistence {
  _MemoryWishlist([List<MenuItem>? initial]) : items = initial ?? [];

  List<MenuItem> items;
  bool failNextSave = false;

  @override
  Future<List<MenuItem>> load() async => List.unmodifiable(items);

  @override
  Future<void> save(List<MenuItem> value) async {
    if (failNextSave) {
      failNextSave = false;
      throw StateError('storage unavailable');
    }
    items = List.unmodifiable(value);
  }
}
