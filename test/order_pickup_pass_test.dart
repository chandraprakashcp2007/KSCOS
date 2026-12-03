import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/order.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);
  Order makeOrder({
    bool active = true,
    String paymentStatus = 'paid',
    DateTime? expiry,
    DateTime? redeemedAt,
    String? token,
  }) {
    return Order(
      id: 'order-1',
      shopId: 'shop-1',
      shopName: 'Main Food Court',
      studentId: 'student-1',
      studentName: 'Student',
      items: const [],
      totalAmount: 100,
      status: OrderStatus.readyForPickup,
      createdAt: now,
      pickupToken: token ?? List.filled(64, 'a').join(),
      pickupPassActive: active,
      paymentStatus: paymentStatus,
      pickupExpiresAt: expiry ?? now.add(const Duration(hours: 1)),
      pickupRedeemedAt: redeemedAt,
    );
  }

  test(
    'pickup QR is available only after server activation and cash payment',
    () {
      expect(makeOrder().hasUsablePickupPassAt(now), isTrue);
      expect(makeOrder(active: false).hasUsablePickupPassAt(now), isFalse);
      expect(
        makeOrder(paymentStatus: 'pending').hasUsablePickupPassAt(now),
        isFalse,
      );
    },
  );

  test('expired, redeemed, and malformed pickup tokens are rejected', () {
    expect(makeOrder(expiry: now).hasUsablePickupPassAt(now), isFalse);
    expect(makeOrder(redeemedAt: now).hasUsablePickupPassAt(now), isFalse);
    expect(makeOrder(token: 'predictable').hasUsablePickupPassAt(now), isFalse);
  });
}
