import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/features/owner/inventory_movement_history_sheet.dart';
import 'package:kscos_canteen/shared/models/shop.dart';
import 'package:kscos_canteen/shared/repositories/owner_inventory_repository.dart';

const shop = Shop(
  id: 'shop-a',
  name: 'Main Food Court',
  type: ShopType.mainFoodCourt,
  location: 'Campus',
  timing: '9:00–17:00',
  bannerUrl: '',
  description: '',
  tags: [],
);

ShopInventoryMovement movement(String id, String name, String reason) =>
    ShopInventoryMovement(
      id: id,
      menuItemId: id,
      shopId: 'shop-a',
      quantityDelta: 4,
      resultingQuantity: 12,
      reason: reason,
      createdAt: DateTime.utc(2026, 12, 1),
      menuItemName: name,
    );

class FakeInventoryRepository implements OwnerInventoryRepository {
  int requestedOffset = 0;
  bool failFirstPage = false;
  int pageOneAttempts = 0;

  @override
  Future<InventoryMovementPage> fetchMovementPage({
    required String shopId,
    required int offset,
    required int pageSize,
    DateTime? fromInclusive,
    DateTime? toExclusive,
  }) async {
    requestedOffset = offset;
    if (offset == 0 && failFirstPage && pageOneAttempts++ == 0) {
      throw StateError('Temporary service error');
    }
    if (shopId != 'shop-a') throw StateError('Wrong shop');
    return offset == 0
        ? InventoryMovementPage(
            movements: [
              movement('1', 'Tea', 'Morning restock'),
              movement('2', 'Coffee', 'Counter sale'),
            ],
            hasNextPage: true,
          )
        : InventoryMovementPage(
            movements: [movement('51', 'Juice', 'Inventory correction')],
            hasNextPage: false,
          );
  }

  @override
  Future<List<ShopInventoryItem>> listForShop(String shopId) async => const [];

  @override
  Future<InventoryAdjustmentReceipt> adjustStock({
    required String shopId,
    required String menuItemId,
    required int quantityDelta,
    required String reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<void> updateItemAvailability({
    required String shopId,
    required String menuItemId,
    required bool isAvailable,
  }) async {}
}

void main() {
  testWidgets(
    'search filters current page and next loads the next server page',
    (tester) async {
      final repository = FakeInventoryRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ownerInventoryRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Material(child: InventoryMovementHistorySheet(shop: shop)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Tea:'), findsOneWidget);
      expect(find.textContaining('Coffee:'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('inventory-movement-search')),
        'restock',
      );
      await tester.pump();
      expect(find.textContaining('Tea:'), findsOneWidget);
      expect(find.textContaining('Coffee:'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('inventory-movement-search')),
        'no match',
      );
      await tester.pump();
      expect(
        find.text('No movements on this page match your search.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('inventory-movement-search')),
        '',
      );
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(repository.requestedOffset, 50);
      expect(find.textContaining('Juice:'), findsOneWidget);
      expect(find.textContaining('Tea:'), findsNothing);
    },
  );

  testWidgets('movement history exposes retry after repository failure', (
    tester,
  ) async {
    final repository = FakeInventoryRepository()..failFirstPage = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ownerInventoryRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Material(child: InventoryMovementHistorySheet(shop: shop)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stock history could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tea:'), findsOneWidget);
  });
}
