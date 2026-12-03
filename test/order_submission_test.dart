import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/order_submission.dart';
import 'package:kscos_canteen/shared/repositories/mock_campus_repository.dart';

void main() {
  final item = MockCampusRepository.instance.menuItems.first;

  group('OrderSubmissionRequest', () {
    test(
      'serializes only server-verifiable identifiers, quantities and options',
      () {
        final request = OrderSubmissionRequest.create(
          studentId: 'student-1',
          shopId: item.shopId,
          items: [CartItem(item: item, quantity: 2, selectedOption: 'Large')],
          couponCode: ' kiot20 ',
          idempotencyKey: 'request-1',
        );

        expect(request.couponCode, 'KIOT20');
        expect(request.toRpcParameters(), {
          'p_student_id': 'student-1',
          'p_shop_id': item.shopId,
          'p_items': [
            {'menu_item_id': item.id, 'quantity': 2, 'custom_option': 'Large'},
          ],
          'p_coupon_code': 'KIOT20',
          'p_idempotency_key': 'request-1',
        });
        expect(request.toRpcParameters().toString(), isNot(contains('price')));
      },
    );

    test('rejects mixed-shop lines and invalid quantities', () {
      final otherShopItem = MockCampusRepository.instance.menuItems.firstWhere(
        (candidate) => candidate.shopId != item.shopId,
      );

      expect(
        () => OrderSubmissionRequest.create(
          studentId: 'student-1',
          shopId: item.shopId,
          items: [CartItem(item: otherShopItem, quantity: 1)],
          couponCode: null,
          idempotencyKey: 'request-2',
        ),
        throwsArgumentError,
      );
      expect(
        () => OrderSubmissionRequest.create(
          studentId: 'student-1',
          shopId: item.shopId,
          items: [CartItem(item: item, quantity: 100)],
          couponCode: null,
          idempotencyKey: 'request-3',
        ),
        throwsArgumentError,
      );
    });

    test('rejects unavailable products and missing idempotency keys', () {
      final unavailable = MenuItem(
        id: item.id,
        shopId: item.shopId,
        name: item.name,
        description: item.description,
        price: item.price,
        category: item.category,
        imageUrl: item.imageUrl,
        isAvailable: false,
      );

      expect(
        () => OrderSubmissionRequest.create(
          studentId: 'student-1',
          shopId: item.shopId,
          items: [CartItem(item: unavailable, quantity: 1)],
          couponCode: null,
          idempotencyKey: 'request-4',
        ),
        throwsArgumentError,
      );
      expect(
        () => OrderSubmissionRequest.create(
          studentId: 'student-1',
          shopId: item.shopId,
          items: [CartItem(item: item, quantity: 1)],
          couponCode: null,
          idempotencyKey: ' ',
        ),
        throwsArgumentError,
      );
    });
  });

  group('OrderSubmissionReceipt', () {
    test(
      'requires an explicit server success response and confirmation fields',
      () {
        expect(
          () => OrderSubmissionReceipt.fromRpcResponse({'success': false}),
          throwsFormatException,
        );
        expect(
          () => OrderSubmissionReceipt.fromRpcResponse({
            'success': true,
            'order_id': 'order-1',
            'grand_total': 25,
          }),
          throwsFormatException,
        );
      },
    );

    test('converts a valid server receipt into an order with server total', () {
      final request = OrderSubmissionRequest.create(
        studentId: 'student-1',
        shopId: item.shopId,
        items: [CartItem(item: item, quantity: 1)],
        couponCode: null,
        idempotencyKey: 'request-5',
      );
      final receipt = OrderSubmissionReceipt.fromRpcResponse({
        'success': true,
        'order_id': 'order-5',
        'grand_total': 42.5,
        'pickup_token': 'opaque-server-token',
        'created_at': '2026-11-30T10:00:00Z',
        'status_updated_at': '2026-11-30T10:00:00Z',
        'response_deadline_at': '2026-11-30T10:10:00Z',
        'pickup_expires_at': '2026-12-01T10:00:00Z',
      });

      final order = receipt.toOrder(
        request,
        shopName: 'Main Food Court',
        studentName: 'Campus Student',
      );
      expect(order.id, 'order-5');
      expect(order.totalAmount, 42.5);
      expect(order.status, OrderStatus.pendingAcceptance);
      expect(order.pickupToken, 'opaque-server-token');
      expect(order.items, hasLength(1));
    });
  });
}
