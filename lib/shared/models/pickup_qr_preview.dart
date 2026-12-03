class PickupQrPreview {
  final String transactionId;
  final String shopId;
  final String shopName;
  final String paymentMethod;
  final String paymentStatus;
  final double amount;
  final DateTime expiresAt;
  final List<PickupQrPreviewLine> items;

  const PickupQrPreview({
    required this.transactionId,
    required this.shopId,
    required this.shopName,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.amount,
    required this.expiresAt,
    required this.items,
  });

  factory PickupQrPreview.fromRpcResponse(Object? response) {
    if (response is! Map) {
      throw const FormatException(
        'The campus service returned an invalid QR preview.',
      );
    }
    if (response['status'] != 'valid') {
      final status = response['status'] as String?;
      throw StateError(switch (status) {
        'expired' => 'This QR has expired.',
        'already_redeemed' => 'This QR has already been used.',
        'wrong_shop' => 'This QR belongs to a different shop.',
        'wrong_status' => 'This transaction is not eligible for handover.',
        _ => 'The campus service did not find a valid pickup QR.',
      });
    }
    if (response['transaction_id'] is! String ||
        response['shop_id'] is! String ||
        response['shop_name'] is! String ||
        response['payment_method'] is! String ||
        response['payment_status'] is! String ||
        response['amount'] is! num ||
        !(response['amount'] as num).toDouble().isFinite ||
        (response['amount'] as num).toDouble() <= 0 ||
        response['expires_at'] is! String ||
        response['items'] is! List) {
      throw const FormatException(
        'The campus service returned malformed QR details.',
      );
    }
    final expiry = DateTime.tryParse(response['expires_at'] as String);
    if (expiry == null) {
      throw const FormatException('Invalid pickup QR expiry.');
    }
    final lines = (response['items'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid pickup QR items.');
          }
          return PickupQrPreviewLine.fromRow(item);
        })
        .toList(growable: false);
    if (lines.isEmpty) {
      throw const FormatException('Pickup QR has no item details.');
    }
    return PickupQrPreview(
      transactionId: response['transaction_id'] as String,
      shopId: response['shop_id'] as String,
      shopName: response['shop_name'] as String,
      paymentMethod: response['payment_method'] as String,
      paymentStatus: response['payment_status'] as String,
      amount: (response['amount'] as num).toDouble(),
      expiresAt: expiry.toLocal(),
      items: lines,
    );
  }
}

class PickupQrPreviewLine {
  final String itemName;
  final int quantity;
  final double unitPrice;

  const PickupQrPreviewLine({
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
  });

  factory PickupQrPreviewLine.fromRow(Map<String, dynamic> row) {
    final name = row['item_name'];
    final quantity = row['quantity'];
    final price = row['unit_price'];
    if (name is! String ||
        name.trim().isEmpty ||
        quantity is! int ||
        quantity < 1 ||
        price is! num ||
        !price.toDouble().isFinite ||
        price < 0) {
      throw const FormatException('Invalid pickup QR item.');
    }
    return PickupQrPreviewLine(
      itemName: name,
      quantity: quantity,
      unitPrice: price.toDouble(),
    );
  }

  double get total => quantity * unitPrice;
}
