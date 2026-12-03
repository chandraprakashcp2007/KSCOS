import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/counter_transaction.dart';

void main() {
  final row = <String, dynamic>{
    'id': 'sale-1',
    'shop_id': 'shop-1',
    'amount': 25.0,
    'payment_method': 'cash',
    'payment_status': 'paid',
    'created_at': '2026-12-01T10:00:00Z',
    'qr_expires_at': '2026-12-01T12:00:00Z',
    'qr_redeemed_at': null,
    'counter_transaction_items': [
      <String, dynamic>{
        'item_name': 'Lemon Juice',
        'unit_price': 12.5,
        'quantity': 2,
      },
    ],
  };

  test('parses a shop-scoped cash transaction and its receipt lines', () {
    final transaction = CounterTransaction.fromRow(row);

    expect(transaction.id, 'sale-1');
    expect(transaction.shopId, 'shop-1');
    expect(transaction.amount, 25);
    expect(transaction.paymentMethod, 'cash');
    expect(transaction.isRedeemed, isFalse);
    expect(transaction.items.single.itemName, 'Lemon Juice');
    expect(transaction.items.single.lineTotal, 25);
  });

  test('parses redemption state and rejects malformed/private data', () {
    final transaction = CounterTransaction.fromRow({
      ...row,
      'qr_redeemed_at': '2026-12-01T10:20:00Z',
    });
    expect(transaction.isRedeemed, isTrue);

    expect(
      () => CounterTransaction.fromRow({...row, 'payment_method': 'online'}),
      throwsFormatException,
    );
    expect(
      () => CounterTransaction.fromRow({
        ...row,
        'counter_transaction_items': [
          {'item_name': 'Bad', 'unit_price': -1, 'quantity': 0},
        ],
      }),
      throwsFormatException,
    );
  });
}
