import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/pickup_qr_preview.dart';

void main() {
  Map<String, Object?> validPreview() => {
    'status': 'valid',
    'transaction_id': 'sale-1',
    'shop_id': 'shop-1',
    'shop_name': 'Main Food Court',
    'payment_method': 'cash',
    'payment_status': 'paid',
    'amount': 25.0,
    'expires_at': DateTime.now()
        .add(const Duration(hours: 1))
        .toUtc()
        .toIso8601String(),
    'items': [
      <String, Object?>{'item_name': 'Idli', 'quantity': 2, 'unit_price': 12.5},
    ],
  };

  test('parses the server preview before staff confirms handover', () {
    final preview = PickupQrPreview.fromRpcResponse(validPreview());
    expect(preview.transactionId, 'sale-1');
    expect(preview.shopId, 'shop-1');
    expect(preview.items.single.total, 25);
    expect(preview.paymentStatus, 'paid');
  });

  test('maps invalid, expired, used, wrong-shop and wrong-state responses', () {
    for (final status in [
      'invalid',
      'expired',
      'already_redeemed',
      'wrong_shop',
      'wrong_status',
    ]) {
      expect(
        () => PickupQrPreview.fromRpcResponse({'status': status}),
        throwsStateError,
      );
    }
  });

  test('rejects missing or malformed receipt details', () {
    expect(
      () => PickupQrPreview.fromRpcResponse({...validPreview(), 'items': []}),
      throwsFormatException,
    );
    expect(
      () => PickupQrPreview.fromRpcResponse({
        ...validPreview(),
        'amount': double.nan,
      }),
      throwsFormatException,
    );
  });
}
