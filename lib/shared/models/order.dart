import 'cart_item.dart';

enum RefundStatus { notApplicable, pending, processed, failed }

enum OrderStatus {
  pendingAcceptance,
  placed,
  accepted,
  rejected,
  expired,
  preparing,
  readyForPickup,
  outForDelivery,
  completed,
  cancelled,
  failed,
}

extension OrderStatusExtension on OrderStatus {
  String get displayTitle {
    switch (this) {
      case OrderStatus.pendingAcceptance:
        return 'Waiting for Shop';
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.rejected:
        return 'Rejected by Shop';
      case OrderStatus.expired:
        return 'Shop Response Timed Out';
      case OrderStatus.accepted:
        return 'Accepted by Stall';
      case OrderStatus.preparing:
        return 'Preparing / In Progress';
      case OrderStatus.readyForPickup:
        return 'Ready for Pickup';
      case OrderStatus.outForDelivery:
        return 'Out for Campus Delivery';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.failed:
        return 'Order Failed';
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.pendingAcceptance:
      case OrderStatus.placed:
        return 0;
      case OrderStatus.rejected:
      case OrderStatus.expired:
        return -1;
      case OrderStatus.accepted:
        return 1;
      case OrderStatus.preparing:
        return 2;
      case OrderStatus.readyForPickup:
      case OrderStatus.outForDelivery:
        return 3;
      case OrderStatus.completed:
        return 4;
      case OrderStatus.cancelled:
      case OrderStatus.failed:
        return -1;
    }
  }
}

class Order {
  final String id;
  final String shopId;
  final String shopName;
  final String studentId;
  final String studentName;
  final List<CartItem> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;
  final String pickupToken;
  final bool isDelivery;
  final String? deliveryLocation;
  final String? deliveryPartnerId;
  final DateTime? statusUpdatedAt;
  final DateTime? responseDeadlineAt;
  final DateTime? pickupExpiresAt;
  final DateTime? pickupRedeemedAt;
  final bool pickupPassActive;
  final String paymentStatus;
  final String paymentMethod;
  final RefundStatus refundStatus;
  final double refundAmount;

  const Order({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.studentId,
    required this.studentName,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.pickupToken,
    this.isDelivery = false,
    this.deliveryLocation,
    this.deliveryPartnerId,
    this.statusUpdatedAt,
    this.responseDeadlineAt,
    this.pickupExpiresAt,
    this.pickupRedeemedAt,
    this.pickupPassActive = false,
    this.paymentStatus = 'pending',
    this.paymentMethod = 'cash_at_pickup',
    this.refundStatus = RefundStatus.notApplicable,
    this.refundAmount = 0,
  });

  bool hasUsablePickupPassAt(DateTime now) =>
      pickupPassActive &&
      paymentStatus == 'paid' &&
      pickupToken.length == 64 &&
      RegExp(r'^[0-9a-f]{64}$').hasMatch(pickupToken) &&
      pickupExpiresAt != null &&
      pickupExpiresAt!.isAfter(now) &&
      pickupRedeemedAt == null;

  Order copyWith({
    String? id,
    String? shopId,
    String? shopName,
    String? studentId,
    String? studentName,
    List<CartItem>? items,
    double? totalAmount,
    OrderStatus? status,
    DateTime? createdAt,
    String? pickupToken,
    bool? isDelivery,
    String? deliveryLocation,
    String? deliveryPartnerId,
    DateTime? statusUpdatedAt,
    DateTime? responseDeadlineAt,
    DateTime? pickupExpiresAt,
    DateTime? pickupRedeemedAt,
    bool? pickupPassActive,
    String? paymentStatus,
    String? paymentMethod,
    RefundStatus? refundStatus,
    double? refundAmount,
  }) {
    return Order(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      pickupToken: pickupToken ?? this.pickupToken,
      isDelivery: isDelivery ?? this.isDelivery,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      deliveryPartnerId: deliveryPartnerId ?? this.deliveryPartnerId,
      statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
      responseDeadlineAt: responseDeadlineAt ?? this.responseDeadlineAt,
      pickupExpiresAt: pickupExpiresAt ?? this.pickupExpiresAt,
      pickupRedeemedAt: pickupRedeemedAt ?? this.pickupRedeemedAt,
      pickupPassActive: pickupPassActive ?? this.pickupPassActive,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      refundStatus: refundStatus ?? this.refundStatus,
      refundAmount: refundAmount ?? this.refundAmount,
    );
  }
}
