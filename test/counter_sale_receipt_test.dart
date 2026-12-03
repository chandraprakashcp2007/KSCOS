import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/counter_sale_receipt.dart';

void main() {
  test(
    'accepts only a server-confirmed cash receipt with a scoped secure QR',
    () {
      final receipt = CounterSaleReceipt.fromRpcResponse({
        'success': true,
        'status': 'paid',
        'transaction_id': 'cbe2d7cf-cfb8-44ab-8bd4-7847ef5288a3',
        'amount': 45.5,
        'payment_method': 'cash',
        'qr_token': 'KSCOS-CASH-${List.filled(64, 'a').join()}',
        'qr_expires_at': DateTime.now()
            .add(const Duration(hours: 1))
            .toUtc()
            .toIso8601String(),
      });

      expect(receipt.amount, 45.5);
      expect(receipt.qrToken, startsWith('KSCOS-CASH-'));
      expect(receipt.qrExpiresAt.isAfter(DateTime.now()), isTrue);
    },
  );

  test('rejects failed, zero-value, malformed, and expired receipts', () {
    final expired = DateTime.now()
        .subtract(const Duration(minutes: 1))
        .toUtc()
        .toIso8601String();
    Map<String, Object?> response({
      bool success = true,
      num amount = 10,
      String token = '',
      String expiry = '',
    }) => {
      'success': success,
      'status': 'paid',
      'transaction_id': 'sale-1',
      'amount': amount,
      'payment_method': 'cash',
      'qr_token': token.isEmpty
          ? 'KSCOS-CASH-${List.filled(64, 'b').join()}'
          : token,
      'qr_expires_at': expiry.isEmpty
          ? DateTime.now()
                .add(const Duration(hours: 1))
                .toUtc()
                .toIso8601String()
          : expiry,
    };

    expect(
      () => CounterSaleReceipt.fromRpcResponse(response(success: false)),
      throwsFormatException,
    );
    expect(
      () => CounterSaleReceipt.fromRpcResponse(response(amount: 0)),
      throwsFormatException,
    );
    expect(
      () => CounterSaleReceipt.fromRpcResponse(response(token: 'sale-1')),
      throwsFormatException,
    );
    expect(
      () => CounterSaleReceipt.fromRpcResponse(response(expiry: expired)),
      throwsFormatException,
    );
  });
}
