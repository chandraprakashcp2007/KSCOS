import 'cart_item.dart';
import 'order.dart';

/// A validated order intent. Prices are intentionally omitted from the RPC
/// payload so the server remains authoritative for pricing and availability.
class OrderSubmissionRequest {
  final String studentId;
  final String shopId;
  final String couponCode;
  final String idempotencyKey;
  final List<CartItem> items;

  const OrderSubmissionRequest._({
    required this.studentId,
    required this.shopId,
    required this.couponCode,
    required this.idempotencyKey,
    required this.items,
  });

  factory OrderSubmissionRequest.create({
    required String studentId,
    required String shopId,
    required List<CartItem> items,
    required String? couponCode,
    required String idempotencyKey,
  }) {
    if (studentId.trim().isEmpty) {
      throw ArgumentError.value(
        studentId,
        'studentId',
        'Student ID is required.',
      );
    }
    if (shopId.trim().isEmpty) {
      throw ArgumentError.value(shopId, 'shopId', 'Shop ID is required.');
    }
    if (items.isEmpty) {
      throw ArgumentError('At least one order item is required.');
    }
    if (idempotencyKey.trim().isEmpty || idempotencyKey.length > 128) {
      throw ArgumentError.value(
        idempotencyKey,
        'idempotencyKey',
        'A non-empty idempotency key of at most 128 characters is required.',
      );
    }

    for (final line in items) {
      if (line.item.shopId != shopId) {
        throw ArgumentError(
          'An order cannot contain items from multiple shops.',
        );
      }
      if (line.quantity < 1 || line.quantity > 99) {
        throw ArgumentError('Each item quantity must be between 1 and 99.');
      }
      if (!line.item.price.isFinite || line.item.price < 0) {
        throw ArgumentError(
          'Order items must have a valid non-negative price.',
        );
      }
      if (!line.item.isAvailable) {
        throw ArgumentError(
          'Remove unavailable items before placing the order.',
        );
      }
    }

    final normalizedCoupon = couponCode?.trim().toUpperCase() ?? '';
    return OrderSubmissionRequest._(
      studentId: studentId.trim(),
      shopId: shopId,
      couponCode: normalizedCoupon,
      idempotencyKey: idempotencyKey.trim(),
      items: List.unmodifiable(items),
    );
  }

  Map<String, dynamic> toRpcParameters() => {
    'p_student_id': studentId,
    'p_shop_id': shopId,
    'p_items': items
        .map(
          (line) => {
            'menu_item_id': line.item.id,
            'quantity': line.quantity,
            'custom_option': line.selectedOption,
          },
        )
        .toList(growable: false),
    'p_coupon_code': couponCode.isEmpty ? null : couponCode,
    'p_idempotency_key': idempotencyKey,
  };
}

/// The minimum server response required to report that an order was accepted
/// by the transaction endpoint.
class OrderSubmissionReceipt {
  final String orderId;
  final double grandTotal;
  final String pickupToken;
  final DateTime createdAt;
  final DateTime? statusUpdatedAt;
  final DateTime? responseDeadlineAt;
  final DateTime pickupExpiresAt;

  const OrderSubmissionReceipt({
    required this.orderId,
    required this.grandTotal,
    required this.pickupToken,
    required this.createdAt,
    this.statusUpdatedAt,
    this.responseDeadlineAt,
    required this.pickupExpiresAt,
  });

  factory OrderSubmissionReceipt.fromRpcResponse(Object? response) {
    if (response is! Map ||
        response['success'] != true ||
        response['order_id'] is! String ||
        (response['order_id'] as String).isEmpty ||
        response['grand_total'] is! num ||
        !(response['grand_total'] as num).toDouble().isFinite ||
        response['pickup_token'] is! String ||
        (response['pickup_token'] as String).isEmpty) {
      throw const FormatException(
        'The campus service did not return a valid order confirmation.',
      );
    }

    final createdAtValue = response['created_at'];
    final createdAt = createdAtValue is String
        ? DateTime.tryParse(createdAtValue)?.toLocal()
        : null;
    if (createdAt == null) {
      throw const FormatException(
        'The campus service returned an invalid order timestamp.',
      );
    }

    DateTime? optionalDate(String key) {
      final value = response[key];
      if (value == null) return null;
      if (value is! String) {
        throw FormatException('Invalid $key in order confirmation.');
      }
      final parsed = DateTime.tryParse(value);
      if (parsed == null) {
        throw FormatException('Invalid $key in order confirmation.');
      }
      return parsed.toLocal();
    }

    return OrderSubmissionReceipt(
      orderId: response['order_id'] as String,
      grandTotal: (response['grand_total'] as num).toDouble(),
      pickupToken: response['pickup_token'] as String,
      createdAt: createdAt,
      statusUpdatedAt: optionalDate('status_updated_at'),
      responseDeadlineAt: optionalDate('response_deadline_at'),
      pickupExpiresAt: _requiredDate(
        response['pickup_expires_at'],
        'pickup_expires_at',
      ),
    );
  }

  static DateTime _requiredDate(Object? value, String key) {
    if (value is! String) {
      throw FormatException('Missing $key in order confirmation.');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw FormatException('Invalid $key in order confirmation.');
    }
    return parsed.toLocal();
  }

  Order toOrder(
    OrderSubmissionRequest request, {
    required String shopName,
    required String studentName,
  }) {
    return Order(
      id: orderId,
      shopId: request.shopId,
      shopName: shopName,
      studentId: request.studentId,
      studentName: studentName,
      items: request.items,
      totalAmount: grandTotal,
      status: OrderStatus.pendingAcceptance,
      createdAt: createdAt,
      pickupToken: pickupToken,
      statusUpdatedAt: statusUpdatedAt,
      responseDeadlineAt: responseDeadlineAt,
      pickupExpiresAt: pickupExpiresAt,
    );
  }
}
