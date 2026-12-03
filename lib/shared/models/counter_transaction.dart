class CounterTransactionPage {
  const CounterTransactionPage({
    required this.transactions,
    required this.hasNextPage,
  });

  final List<CounterTransaction> transactions;
  final bool hasNextPage;
}

class CounterTransactionLine {
  final String itemName;
  final double unitPrice;
  final int quantity;

  const CounterTransactionLine({
    required this.itemName,
    required this.unitPrice,
    required this.quantity,
  });

  factory CounterTransactionLine.fromRow(Map<String, dynamic> row) {
    final name = row['item_name'];
    final price = row['unit_price'];
    final quantity = row['quantity'];
    if (name is! String ||
        name.trim().isEmpty ||
        price is! num ||
        !price.toDouble().isFinite ||
        price < 0 ||
        quantity is! int ||
        quantity < 1 ||
        quantity > 99) {
      throw const FormatException('Invalid counter transaction line.');
    }
    return CounterTransactionLine(
      itemName: name,
      unitPrice: price.toDouble(),
      quantity: quantity,
    );
  }

  double get lineTotal => unitPrice * quantity;
}

class CounterTransaction {
  final String id;
  final String shopId;
  final double amount;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime qrExpiresAt;
  final DateTime? qrRedeemedAt;
  final List<CounterTransactionLine> items;

  const CounterTransaction({
    required this.id,
    required this.shopId,
    required this.amount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.createdAt,
    required this.qrExpiresAt,
    required this.qrRedeemedAt,
    required this.items,
  });

  factory CounterTransaction.fromRow(Map<String, dynamic> row) {
    final id = row['id'];
    final shopId = row['shop_id'];
    final amount = row['amount'];
    final paymentMethod = row['payment_method'];
    final paymentStatus = row['payment_status'];
    final createdAt = _date(row['created_at'], 'created_at');
    final qrExpiresAt = _date(row['qr_expires_at'], 'qr_expires_at');
    final redeemedAt = row['qr_redeemed_at'] == null
        ? null
        : _date(row['qr_redeemed_at'], 'qr_redeemed_at');
    final rawItems = row['counter_transaction_items'];
    if (id is! String ||
        id.isEmpty ||
        shopId is! String ||
        shopId.isEmpty ||
        amount is! num ||
        !amount.toDouble().isFinite ||
        amount <= 0 ||
        paymentMethod != 'cash' ||
        !const {'paid', 'refunded'}.contains(paymentStatus) ||
        rawItems is! List) {
      throw const FormatException('Invalid counter transaction.');
    }
    return CounterTransaction(
      id: id,
      shopId: shopId,
      amount: amount.toDouble(),
      paymentMethod: paymentMethod as String,
      paymentStatus: paymentStatus as String,
      createdAt: createdAt,
      qrExpiresAt: qrExpiresAt,
      qrRedeemedAt: redeemedAt,
      items: rawItems
          .map((entry) {
            if (entry is! Map<String, dynamic>) {
              throw const FormatException('Invalid counter transaction item.');
            }
            return CounterTransactionLine.fromRow(entry);
          })
          .toList(growable: false),
    );
  }

  static DateTime _date(Object? value, String field) {
    if (value is! String) throw FormatException('Missing $field.');
    final parsed = DateTime.tryParse(value);
    if (parsed == null) throw FormatException('Invalid $field.');
    return parsed.toLocal();
  }

  bool get isRedeemed => qrRedeemedAt != null;
}
