import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';
import 'package:kscos_canteen/shared/repositories/mock_campus_repository.dart';

void main() {
  group('order state integrity', () {
    test('new app sessions do not show a fabricated order', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(ordersProvider), isEmpty);
    });

    test('checkout idempotency key is reused for retries and changes after cart edits', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final cart = container.read(cartProvider.notifier);
      final firstItem = MockCampusRepository.instance.menuItems.first;
      final secondItem = MockCampusRepository.instance.menuItems.firstWhere(
        (item) => item.shopId == firstItem.shopId && item.id != firstItem.id,
      );

      cart.addItem(firstItem, 'Main Food Court');
      final firstKey = container.read(cartProvider).checkoutIdempotencyKey;
      expect(container.read(cartProvider).checkoutIdempotencyKey, firstKey);

      cart.addItem(secondItem, 'Main Food Court');
      final editedCartKey = container.read(cartProvider).checkoutIdempotencyKey;
      expect(editedCartKey, isNot(firstKey));

      cart.clearCart();
      expect(container.read(cartProvider).checkoutIdempotencyKey, isNull);

      cart.addItem(firstItem, 'Main Food Court');
      expect(
        container.read(cartProvider).checkoutIdempotencyKey,
        isNot(editedCartKey),
      );
    });

    test(
      'cart rejects invalid quantity and unavailable products without mutation',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final cart = container.read(cartProvider.notifier);
        final item = MockCampusRepository.instance.menuItems.first;
        final before = container.read(cartProvider);

        expect(cart.addItem(item, 'Main Food Court', quantity: 0), isFalse);
        expect(cart.addItem(item, 'Main Food Court', quantity: 100), isFalse);
        expect(
          cart.addItem(
            MenuItem(
              id: 'sold-out',
              shopId: item.shopId,
              name: 'Sold out item',
              description: '',
              price: 10,
              category: 'Test',
              imageUrl: '',
              isAvailable: false,
            ),
            'Main Food Court',
          ),
          isFalse,
        );
        expect(container.read(cartProvider).items, before.items);
        expect(container.read(cartProvider).checkoutIdempotencyKey, isNull);
      },
    );

    test(
      'cart quantity edits target one option and enforce the server limit',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final cart = container.read(cartProvider.notifier);
        final item = MockCampusRepository.instance.menuItems.first;

        expect(
          cart.addItem(item, 'Main Food Court', quantity: 2, option: 'Large'),
          isTrue,
        );
        expect(
          cart.addItem(item, 'Main Food Court', quantity: 3, option: 'Regular'),
          isTrue,
        );

        expect(
          cart.updateQuantity(item.id, 99, selectedOption: 'Large'),
          isTrue,
        );
        expect(
          cart.updateQuantity(item.id, 100, selectedOption: 'Regular'),
          isFalse,
        );
        final lines = container.read(cartProvider).items;
        expect(
          lines.firstWhere((line) => line.selectedOption == 'Large').quantity,
          99,
        );
        expect(
          lines.firstWhere((line) => line.selectedOption == 'Regular').quantity,
          3,
        );
      },
    );
  });
}
