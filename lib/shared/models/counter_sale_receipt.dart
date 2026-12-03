class CounterSaleReceipt {
  final String transactionId;
  final double amount;
  final String qrToken;
  final DateTime qrExpiresAt;

  const CounterSaleReceipt({
    required this.transactionId,
    required this.amount,
    required this.qrToken,
    required this.qrExpiresAt,
  });

  factory CounterSaleReceipt.fromRpcResponse(Object? response) {
    if (response is! Map ||
        response['success'] != true ||
        response['status'] != 'paid' ||
        response['transaction_id'] is! String ||
        (response['transaction_id'] as String).isEmpty ||
        response['amount'] is! num ||
        !(response['amount'] as num).toDouble().isFinite ||
        (response['amount'] as num).toDouble() <= 0 ||
        response['payment_method'] != 'cash' ||
        response['qr_token'] is! String ||
        !RegExp(r'^KSCOS-CASH-[0-9a-f]{64}$')
            .hasMatch(response['qr_token'] as String) ||
        response['qr_expires_at'] is! String) {
      throw const FormatException(
        'The campus service did not authorize a paid counter sale.',
      );
    }
    final expiry = DateTime.tryParse(response['qr_expires_at'] as String);
    if (expiry == null || !expiry.isAfter(DateTime.now())) {
      throw const FormatException(
        'The campus service returned an invalid QR expiry.',
      );
    }
    return CounterSaleReceipt(
      transactionId: response['transaction_id'] as String,
      amount: (response['amount'] as num).toDouble(),
      qrToken: response['qr_token'] as String,
      qrExpiresAt: expiry.toLocal(),
    );
  }
}
