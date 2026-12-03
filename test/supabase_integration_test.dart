import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/order_submission.dart';
import 'package:kscos_canteen/shared/repositories/mock_campus_repository.dart';
import 'package:kscos_canteen/shared/repositories/supabase_campus_repository.dart';

void main() {
  group('Supabase Integration & Offline Fallback Repository Tests', () {
    final repository = SupabaseCampusRepository();

    test(
      'fetchShops returns deterministic shops list via fallback when offline',
      () async {
        final shops = await repository.fetchShops();
        expect(shops.length, equals(5));
        expect(shops[0].id, equals('shop_main_food_court'));
        expect(shops[1].id, equals('shop_b_block_food_court'));
      },
    );

    test(
      'fetchMenuItemsForShop returns correct items list via fallback',
      () async {
        final items = await repository.fetchMenuItemsForShop(
          'shop_main_food_court',
        );
        expect(items.isNotEmpty, isTrue);
        expect(items[0].shopId, equals('shop_main_food_court'));
      },
    );

    test(
      'placeOrderTransaction refuses to create an offline mock order',
      () async {
        final items = [
          CartItem(
            item: MockCampusRepository.instance.menuItems[0],
            quantity: 2,
          ),
        ];

        expect(
          () => repository.placeOrderTransaction(
            shopId: 'shop_main_food_court',
            shopName: 'Main Food Court',
            studentId: 'user-id',
            studentName: 'Campus user',
            items: items,
            couponCode: null,
            idempotencyKey: 'supa_tx_offline_88120',
          ),
          throwsA(isA<StateError>()),
        );
      },
    );

    test('typed order requests cannot create an order while backend is unavailable', () async {
      final item = MockCampusRepository.instance.menuItems.first;
      final request = OrderSubmissionRequest.create(
        studentId: 'user-id',
        shopId: item.shopId,
        items: [CartItem(item: item, quantity: 1)],
        couponCode: null,
        idempotencyKey: 'typed-offline-request',
      );

      expect(
        () => repository.submitOrderRequest(
          request: request,
          shopName: 'Main Food Court',
          studentName: 'Campus user',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('placeOrderTransaction rejects cross-shop items', () async {
      final items = [
        CartItem(
          item: MockCampusRepository.instance.menuItems[0],
          quantity: 1,
        ), // Main Food Court
        CartItem(
          item: MockCampusRepository.instance.menuItems[5],
          quantity: 1,
        ), // B Block Food Court
      ];

      expect(
        () async => await repository.placeOrderTransaction(
          shopId: 'shop_main_food_court',
          shopName: 'Main Food Court',
          studentId: 'usr_kiot_2024_089',
          studentName: 'Sudharsan H',
          items: items,
          couponCode: null,
          idempotencyKey: 'supa_tx_err_1102',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
