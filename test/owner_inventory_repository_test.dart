import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/inventory_overview_summary.dart';
import 'package:kscos_canteen/shared/repositories/owner_inventory_repository.dart';

void main() {
  group('OwnerInventoryAccessPolicy', () {
    test('allows admin and only staff assigned to the requested shop', () {
      expect(
        OwnerInventoryAccessPolicy.canAccess(
          role: 'admin',
          assignedShopId: null,
          requestedShopId: 'shop-a',
        ),
        isTrue,
      );
      expect(
        OwnerInventoryAccessPolicy.canAccess(
          role: 'shop_owner',
          assignedShopId: 'shop-a',
          requestedShopId: 'shop-a',
        ),
        isTrue,
      );
      expect(
        OwnerInventoryAccessPolicy.canAccess(
          role: 'shop_employee',
          assignedShopId: 'shop-a',
          requestedShopId: 'shop-a',
        ),
        isTrue,
      );
    });

    test(
      'denies students, unassigned owners, other shops, and empty shop IDs',
      () {
        for (final input in [
          ('student', 'shop-a', 'shop-a'),
          ('shop_owner', null, 'shop-a'),
          ('shop_owner', 'shop-a', 'shop-b'),
          ('shop_employee', 'shop-a', ''),
          (null, null, 'shop-a'),
        ]) {
          expect(
            OwnerInventoryAccessPolicy.canAccess(
              role: input.$1,
              assignedShopId: input.$2,
              requestedShopId: input.$3,
            ),
            isFalse,
            reason: 'Unexpected access for $input',
          );
        }
      },
    );
  });

  test(
    'inventory overview counts low and zero stock without double-counting',
    () {
      final summary = InventoryOverviewSummary.fromStockLevels([
        (quantity: 0, lowStockThreshold: 3),
        (quantity: 2, lowStockThreshold: 5),
        (quantity: 5, lowStockThreshold: 5),
        (quantity: 9, lowStockThreshold: 5),
      ]);

      expect(summary.trackedProducts, 4);
      expect(summary.outOfStockProducts, 1);
      expect(summary.lowStockProducts, 2);
      expect(summary.trackedUnits, 16);
    },
  );

  group('InventoryAdjustmentRetryKey', () {
    test(
      'reuses a key after retry and changes it when request data changes',
      () {
        final retryKey = InventoryAdjustmentRetryKey();
        var generated = 0;
        String createKey() => 'key-${++generated}';

        String keyFor(int delta, {String reason = 'Restock'}) =>
            retryKey.forRequest(
              shopId: 'shop-a',
              menuItemId: 'tea-1',
              quantityDelta: delta,
              reason: reason,
              createKey: createKey,
            );

        final first = keyFor(8);
        expect(keyFor(8, reason: '  Restock  '), first);
        expect(keyFor(7), isNot(first));
        expect(keyFor(7), 'key-2');
        expect(generated, 2);
      },
    );
  });

  group('Inventory response validation', () {
    test('parses stock and detects low stock', () {
      final item = ShopInventoryItem.fromMap({
        'menu_item_id': 'tea-1',
        'shop_id': 'shop-a',
        'quantity': 3,
        'low_stock_threshold': 5,
        'updated_at': '2026-11-30T10:00:00Z',
        'menu_items': {'name': 'Tea', 'is_available': true},
      });
      expect(item.name, 'Tea');
      expect(item.quantity, 3);
      expect(item.isLowStock, isTrue);
    });

    test('rejects negative quantity or missing server timestamp', () {
      expect(
        () => ShopInventoryItem.fromMap({
          'menu_item_id': 'tea-1',
          'shop_id': 'shop-a',
          'quantity': -1,
          'low_stock_threshold': 5,
          'updated_at': '2026-11-30T10:00:00Z',
        }),
        throwsFormatException,
      );
      expect(
        () => ShopInventoryItem.fromMap({
          'menu_item_id': 'tea-1',
          'shop_id': 'shop-a',
          'quantity': 2,
          'low_stock_threshold': 5,
        }),
        throwsFormatException,
      );
    });

    test('adjustment receipt rejects a mismatched or invalid result', () {
      expect(
        () => InventoryAdjustmentReceipt.fromMap({
          'id': 'movement-1',
          'menu_item_id': 'tea-1',
          'shop_id': 'shop-a',
          'quantity_delta': -3,
          'resulting_quantity': -1,
          'created_at': '2026-11-30T10:00:00Z',
        }),
        throwsFormatException,
      );
    });

    test('parses movement history record', () {
      final movement = ShopInventoryMovement.fromMap({
        'id': 'mov-101',
        'menu_item_id': 'tea-1',
        'shop_id': 'shop-a',
        'quantity_delta': 10,
        'resulting_quantity': 25,
        'reason': 'Stock refill',
        'created_at': '2026-11-30T11:00:00Z',
        'menu_items': {'name': 'Tea'},
      });
      expect(movement.id, 'mov-101');
      expect(movement.quantityDelta, 10);
      expect(movement.resultingQuantity, 25);
      expect(movement.reason, 'Stock refill');
      expect(movement.menuItemName, 'Tea');
    });

    test('rejects invalid movement history record', () {
      expect(
        () => ShopInventoryMovement.fromMap({
          'id': 'mov-101',
          'menu_item_id': 'tea-1',
          'shop_id': 'shop-a',
          'quantity_delta': 'invalid',
          'resulting_quantity': 25,
          'reason': 'Stock refill',
          'created_at': '2026-11-30T11:00:00Z',
        }),
        throwsFormatException,
      );
    });
  });
}
