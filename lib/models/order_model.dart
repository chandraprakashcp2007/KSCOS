import 'dart:convert';
import 'order_item_model.dart';
import 'delivery_partner_model.dart';
import 'order_status.dart';

// ====================================================
// CONSTANTS
// ====================================================

class OrderStatuses {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String preparing = 'preparing';
  static const String ready = 'ready';
  static const String outForDelivery = 'out_for_delivery';
  static const String delivered = 'delivered';
  static const String cancelled = 'cancelled';
  static const String refunded = 'refunded';
}

class PaymentStatuses {
  static const String pending = 'pending';
  static const String paid = 'paid';
  static const String failed = 'failed';
  static const String refunded = 'refunded';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing an order in the KSCOS system.
class OrderModel {
  // Fields
  final String id;
  final String orderNumber;
  final String invoiceNumber;
  final String trackingNumber;
  final String qrCode;
  final String userId;
  final String studentId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String shopId;
  final String shopName;
  final String paymentId;
  final String couponCode;
  final String walletTransactionId;
  final String campusName;
  final String registerNumber;
  final String department;
  final int year;
  final String pickupCounter;
  final String deliveryBlock;
  final String deliveryRoom;
  final int floor;
  final int queueNumber;
  final int estimatedTimeMinutes;
  final int campusCoins;
  final int xpEarned;
  final String deliveryAddress;
  final DeliveryPartner? partner;
  final String deliveryType;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final String cancellationReason;
  final String notes;
  final List<OrderItemModel> items;
  final int totalItems;
  final int totalQuantity;
  final double subtotal;
  final double discountAmount;
  final double couponDiscount;
  final double taxAmount;
  final double serviceCharge;
  final double packingCharge;
  final double deliveryCharge;
  final double walletUsed;
  final double rewardPointsUsed;
  final double rewardPointsEarned;
  final double grandTotal;
  final bool isPaid;
  final bool isAccepted;
  final bool isPreparing;
  final bool isReady;
  final bool isOutForDelivery;
  final bool isDelivered;
  final bool isCancelled;
  final bool isRefunded;
  final bool isScheduled;
  final bool isCampusPickup;
  final bool isRated;
  final bool notificationSent;
  final Map<String, dynamic> metadata;
  final DateTime orderPlacedAt;
  final DateTime? acceptedAt;
  final DateTime? preparingAt;
  final DateTime? readyAt;
  final DateTime? dispatchedAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants
  static const String pendingStatus = OrderStatuses.pending;
  static const String acceptedStatus = OrderStatuses.accepted;
  static const String preparingStatus = OrderStatuses.preparing;
  static const String readyStatus = OrderStatuses.ready;
  static const String outForDeliveryStatus = OrderStatuses.outForDelivery;
  static const String deliveredStatus = OrderStatuses.delivered;
  static const String cancelledStatus = OrderStatuses.cancelled;
  static const String refundedStatus = OrderStatuses.refunded;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.invoiceNumber,
    required this.trackingNumber,
    required this.qrCode,
    required this.userId,
    required this.studentId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.shopId,
    required this.shopName,
    required this.paymentId,
    required this.couponCode,
    required this.walletTransactionId,
    required this.campusName,
    required this.registerNumber,
    required this.department,
    required this.year,
    required this.pickupCounter,
    required this.deliveryBlock,
    required this.deliveryRoom,
    required this.floor,
    required this.queueNumber,
    required this.estimatedTimeMinutes,
    required this.campusCoins,
    required this.xpEarned,
    required this.deliveryAddress,
    this.partner,
    required this.deliveryType,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.cancellationReason,
    required this.notes,
    required this.items,
    required this.totalItems,
    required this.totalQuantity,
    required this.subtotal,
    required this.discountAmount,
    required this.couponDiscount,
    required this.taxAmount,
    required this.serviceCharge,
    required this.packingCharge,
    required this.deliveryCharge,
    required this.walletUsed,
    required this.rewardPointsUsed,
    required this.rewardPointsEarned,
    required this.grandTotal,
    required this.isPaid,
    required this.isAccepted,
    required this.isPreparing,
    required this.isReady,
    required this.isOutForDelivery,
    required this.isDelivered,
    required this.isCancelled,
    required this.isRefunded,
    required this.isScheduled,
    required this.isCampusPickup,
    required this.isRated,
    required this.notificationSent,
    required this.metadata,
    required this.orderPlacedAt,
    this.acceptedAt,
    this.preparingAt,
    this.readyAt,
    this.dispatchedAt,
    this.deliveredAt,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.empty() {
    final now = DateTime.now();
    return OrderModel(
      id: '',
      orderNumber: '',
      invoiceNumber: '',
      trackingNumber: '',
      qrCode: '',
      userId: '',
      studentId: '',
      customerName: '',
      customerEmail: '',
      customerPhone: '',
      shopId: '',
      shopName: '',
      paymentId: '',
      couponCode: '',
      walletTransactionId: '',
      campusName: 'Main Campus',
      registerNumber: '',
      department: '',
      year: 1,
      pickupCounter: '',
      deliveryBlock: '',
      deliveryRoom: '',
      floor: 0,
      queueNumber: 0,
      estimatedTimeMinutes: 20,
      campusCoins: 0,
      xpEarned: 0,
      deliveryAddress: '',
      partner: null,
      deliveryType: 'PICKUP',
      paymentMethod: 'CASH',
      paymentStatus: PaymentStatuses.pending,
      orderStatus: pendingStatus,
      cancellationReason: '',
      notes: '',
      items: [],
      totalItems: 0,
      totalQuantity: 0,
      subtotal: 0.0,
      discountAmount: 0.0,
      couponDiscount: 0.0,
      taxAmount: 0.0,
      serviceCharge: 0.0,
      packingCharge: 0.0,
      deliveryCharge: 0.0,
      walletUsed: 0.0,
      rewardPointsUsed: 0.0,
      rewardPointsEarned: 0.0,
      grandTotal: 0.0,
      isPaid: false,
      isAccepted: false,
      isPreparing: false,
      isReady: false,
      isOutForDelivery: false,
      isDelivered: false,
      isCancelled: false,
      isRefunded: false,
      isScheduled: false,
      isCampusPickup: true,
      isRated: false,
      notificationSent: false,
      metadata: {},
      orderPlacedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory OrderModel.sample() {
    final now = DateTime.now();
    return OrderModel.empty().copyWith(
      id: 'ord_12345',
      orderNumber: 'KSCOS-2024-001',
      customerName: 'John Doe',
      shopName: 'Campus Canteen',
      items: [OrderItemModel.sample()],
      grandTotal: 250.0,
      orderPlacedAt: now,
    ).recalculateTotals();
  }

  factory OrderModel.pending() {
    return OrderModel.empty().copyWith(orderStatus: pendingStatus);
  }

  factory OrderModel.preparing() {
    return OrderModel.empty().copyWith(
      orderStatus: preparingStatus,
      isAccepted: true,
      isPreparing: true,
      preparingAt: DateTime.now(),
    );
  }

  factory OrderModel.ready() {
    return OrderModel.empty().copyWith(
      orderStatus: readyStatus,
      isAccepted: true,
      isPreparing: false,
      isReady: true,
      readyAt: DateTime.now(),
    );
  }

  factory OrderModel.delivered() {
    return OrderModel.empty().copyWith(
      orderStatus: deliveredStatus,
      isAccepted: true,
      isReady: true,
      isDelivered: true,
      deliveredAt: DateTime.now(),
    );
  }

  factory OrderModel.cancelled() {
    return OrderModel.empty().copyWith(
      orderStatus: cancelledStatus,
      isCancelled: true,
      cancelledAt: DateTime.now(),
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? invoiceNumber,
    String? trackingNumber,
    String? qrCode,
    String? userId,
    String? studentId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? shopId,
    String? shopName,
    String? paymentId,
    String? couponCode,
    String? walletTransactionId,
    String? campusName,
    String? registerNumber,
    String? department,
    int? year,
    String? pickupCounter,
    String? deliveryBlock,
    String? deliveryRoom,
    int? floor,
    int? queueNumber,
    int? estimatedTimeMinutes,
    int? campusCoins,
    int? xpEarned,
    String? deliveryAddress,
    DeliveryPartner? partner,
    String? deliveryType,
    String? paymentMethod,
    String? paymentStatus,
    String? orderStatus,
    String? cancellationReason,
    String? notes,
    List<OrderItemModel>? items,
    int? totalItems,
    int? totalQuantity,
    double? subtotal,
    double? discountAmount,
    double? couponDiscount,
    double? taxAmount,
    double? serviceCharge,
    double? packingCharge,
    double? deliveryCharge,
    double? walletUsed,
    double? rewardPointsUsed,
    double? rewardPointsEarned,
    double? grandTotal,
    bool? isPaid,
    bool? isAccepted,
    bool? isPreparing,
    bool? isReady,
    bool? isOutForDelivery,
    bool? isDelivered,
    bool? isCancelled,
    bool? isRefunded,
    bool? isScheduled,
    bool? isCampusPickup,
    bool? isRated,
    bool? notificationSent,
    Map<String, dynamic>? metadata,
    DateTime? orderPlacedAt,
    DateTime? acceptedAt,
    DateTime? preparingAt,
    DateTime? readyAt,
    DateTime? dispatchedAt,
    DateTime? deliveredAt,
    DateTime? cancelledAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      qrCode: qrCode ?? this.qrCode,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      paymentId: paymentId ?? this.paymentId,
      couponCode: couponCode ?? this.couponCode,
      walletTransactionId: walletTransactionId ?? this.walletTransactionId,
      campusName: campusName ?? this.campusName,
      registerNumber: registerNumber ?? this.registerNumber,
      department: department ?? this.department,
      year: year ?? this.year,
      pickupCounter: pickupCounter ?? this.pickupCounter,
      deliveryBlock: deliveryBlock ?? this.deliveryBlock,
      deliveryRoom: deliveryRoom ?? this.deliveryRoom,
      floor: floor ?? this.floor,
      queueNumber: queueNumber ?? this.queueNumber,
      estimatedTimeMinutes: estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      campusCoins: campusCoins ?? this.campusCoins,
      xpEarned: xpEarned ?? this.xpEarned,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      partner: partner ?? this.partner,
      deliveryType: deliveryType ?? this.deliveryType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      notes: notes ?? this.notes,
      items: items ?? this.items,
      totalItems: totalItems ?? this.totalItems,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      couponDiscount: couponDiscount ?? this.couponDiscount,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      packingCharge: packingCharge ?? this.packingCharge,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      walletUsed: walletUsed ?? this.walletUsed,
      rewardPointsUsed: rewardPointsUsed ?? this.rewardPointsUsed,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      grandTotal: grandTotal ?? this.grandTotal,
      isPaid: isPaid ?? this.isPaid,
      isAccepted: isAccepted ?? this.isAccepted,
      isPreparing: isPreparing ?? this.isPreparing,
      isReady: isReady ?? this.isReady,
      isOutForDelivery: isOutForDelivery ?? this.isOutForDelivery,
      isDelivered: isDelivered ?? this.isDelivered,
      isCancelled: isCancelled ?? this.isCancelled,
      isRefunded: isRefunded ?? this.isRefunded,
      isScheduled: isScheduled ?? this.isScheduled,
      isCampusPickup: isCampusPickup ?? this.isCampusPickup,
      isRated: isRated ?? this.isRated,
      notificationSent: notificationSent ?? this.notificationSent,
      metadata: metadata ?? this.metadata,
      orderPlacedAt: orderPlacedAt ?? this.orderPlacedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      preparingAt: preparingAt ?? this.preparingAt,
      readyAt: readyAt ?? this.readyAt,
      dispatchedAt: dispatchedAt ?? this.dispatchedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'invoiceNumber': invoiceNumber,
      'trackingNumber': trackingNumber,
      'qrCode': qrCode,
      'userId': userId,
      'studentId': studentId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'shopId': shopId,
      'shopName': shopName,
      'paymentId': paymentId,
      'couponCode': couponCode,
      'walletTransactionId': walletTransactionId,
      'campusName': campusName,
      'registerNumber': registerNumber,
      'department': department,
      'year': year,
      'pickupCounter': pickupCounter,
      'deliveryBlock': deliveryBlock,
      'deliveryRoom': deliveryRoom,
      'floor': floor,
      'queueNumber': queueNumber,
      'estimatedTimeMinutes': estimatedTimeMinutes,
      'campusCoins': campusCoins,
      'xpEarned': xpEarned,
      'deliveryAddress': deliveryAddress,
      'deliveryType': deliveryType,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'orderStatus': orderStatus,
      'cancellationReason': cancellationReason,
      'notes': notes,
      'items': items.map((x) => x.toMap()).toList(),
      'totalItems': totalItems,
      'totalQuantity': totalQuantity,
      'subtotal': subtotal,
      'discountAmount': discountAmount,
      'couponDiscount': couponDiscount,
      'taxAmount': taxAmount,
      'serviceCharge': serviceCharge,
      'packingCharge': packingCharge,
      'deliveryCharge': deliveryCharge,
      'walletUsed': walletUsed,
      'rewardPointsUsed': rewardPointsUsed,
      'rewardPointsEarned': rewardPointsEarned,
      'grandTotal': grandTotal,
      'isPaid': isPaid,
      'isAccepted': isAccepted,
      'isPreparing': isPreparing,
      'isReady': isReady,
      'isOutForDelivery': isOutForDelivery,
      'isDelivered': isDelivered,
      'isCancelled': isCancelled,
      'isRefunded': isRefunded,
      'isScheduled': isScheduled,
      'isCampusPickup': isCampusPickup,
      'isRated': isRated,
      'notificationSent': notificationSent,
      'metadata': metadata,
      'orderPlacedAt': orderPlacedAt.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'preparingAt': preparingAt?.toIso8601String(),
      'readyAt': readyAt?.toIso8601String(),
      'dispatchedAt': dispatchedAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      orderNumber: map['orderNumber'] ?? '',
      invoiceNumber: map['invoiceNumber'] ?? '',
      trackingNumber: map['trackingNumber'] ?? '',
      qrCode: map['qrCode'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerEmail: map['customerEmail'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      shopId: map['shopId'] ?? '',
      shopName: map['shopName'] ?? '',
      paymentId: map['paymentId'] ?? '',
      couponCode: map['couponCode'] ?? '',
      walletTransactionId: map['walletTransactionId'] ?? '',
      campusName: map['campusName'] ?? '',
      registerNumber: map['registerNumber'] ?? '',
      department: map['department'] ?? '',
      year: map['year'] ?? 1,
      pickupCounter: map['pickupCounter'] ?? '',
      deliveryBlock: map['deliveryBlock'] ?? '',
      deliveryRoom: map['deliveryRoom'] ?? '',
      floor: map['floor'] ?? 0,
      queueNumber: map['queueNumber'] ?? 0,
      estimatedTimeMinutes: map['estimatedTimeMinutes'] ?? 20,
      campusCoins: map['campusCoins'] ?? 0,
      xpEarned: map['xpEarned'] ?? 0,
      deliveryAddress: map['deliveryAddress'] ?? '',
      deliveryType: map['deliveryType'] ?? 'PICKUP',
      paymentMethod: map['paymentMethod'] ?? 'CASH',
      paymentStatus: map['paymentStatus'] ?? PaymentStatuses.pending,
      orderStatus: map['orderStatus'] ?? pendingStatus,
      cancellationReason: map['cancellationReason'] ?? '',
      notes: map['notes'] ?? '',
      items: List<OrderItemModel>.from(map['items']?.map((x) => OrderItemModel.fromMap(x)) ?? []),
      totalItems: (map['totalItems'] ?? 0) as int,
      totalQuantity: (map['totalQuantity'] ?? 0) as int,
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      couponDiscount: (map['couponDiscount'] ?? 0.0).toDouble(),
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      serviceCharge: (map['serviceCharge'] ?? 0.0).toDouble(),
      packingCharge: (map['packingCharge'] ?? 0.0).toDouble(),
      deliveryCharge: (map['deliveryCharge'] ?? 0.0).toDouble(),
      walletUsed: (map['walletUsed'] ?? 0.0).toDouble(),
      rewardPointsUsed: (map['rewardPointsUsed'] ?? 0.0).toDouble(),
      rewardPointsEarned: (map['rewardPointsEarned'] ?? 0.0).toDouble(),
      grandTotal: (map['grandTotal'] ?? 0.0).toDouble(),
      isPaid: map['isPaid'] ?? false,
      isAccepted: map['isAccepted'] ?? false,
      isPreparing: map['isPreparing'] ?? false,
      isReady: map['isReady'] ?? false,
      isOutForDelivery: map['isOutForDelivery'] ?? false,
      isDelivered: map['isDelivered'] ?? false,
      isCancelled: map['isCancelled'] ?? false,
      isRefunded: map['isRefunded'] ?? false,
      isScheduled: map['isScheduled'] ?? false,
      isCampusPickup: map['isCampusPickup'] ?? true,
      isRated: map['isRated'] ?? false,
      notificationSent: map['notificationSent'] ?? false,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      orderPlacedAt: map['orderPlacedAt'] != null ? DateTime.parse(map['orderPlacedAt']) : DateTime.now(),
      acceptedAt: map['acceptedAt'] != null ? DateTime.parse(map['acceptedAt']) : null,
      preparingAt: map['preparingAt'] != null ? DateTime.parse(map['preparingAt']) : null,
      readyAt: map['readyAt'] != null ? DateTime.parse(map['readyAt']) : null,
      dispatchedAt: map['dispatchedAt'] != null ? DateTime.parse(map['dispatchedAt']) : null,
      deliveredAt: map['deliveredAt'] != null ? DateTime.parse(map['deliveredAt']) : null,
      cancelledAt: map['cancelledAt'] != null ? DateTime.parse(map['cancelledAt']) : null,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderModel.fromJson(String source) => OrderModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static OrderModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return OrderModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get formattedOrderNumber => orderNumber.isNotEmpty ? orderNumber : '#${id.substring(0, 8).toUpperCase()}';
  String get formattedInvoice => invoiceNumber.isNotEmpty ? invoiceNumber : 'INV-${id.substring(0, 8).toUpperCase()}';
  String get formattedTracking => trackingNumber.isNotEmpty ? trackingNumber : 'Not Available';
  String get formattedGrandTotal => '₹${grandTotal.toStringAsFixed(2)}';
  String get formattedSubtotal => '₹${subtotal.toStringAsFixed(2)}';
  String get formattedDiscount => '-₹${(discountAmount + couponDiscount).toStringAsFixed(2)}';
  String get formattedTax => '₹${taxAmount.toStringAsFixed(2)}';
  String get formattedDeliveryCharge => '₹${deliveryCharge.toStringAsFixed(2)}';
  String get formattedPackingCharge => '₹${packingCharge.toStringAsFixed(2)}';
  String get formattedWalletUsed => '-₹${walletUsed.toStringAsFixed(2)}';
  String get formattedRewardPoints => rewardPointsEarned.toStringAsFixed(0);

  String get formattedOrderDate {
    return '${orderPlacedAt.day}/${orderPlacedAt.month}/${orderPlacedAt.year}';
  }

  String get formattedDeliveryDate {
    if (deliveredAt == null) return 'Pending';
    return '${deliveredAt!.day}/${deliveredAt!.month}/${deliveredAt!.year}';
  }

  String get displayStatus => orderStatus.replaceAll('_', ' ').toUpperCase();
  String get displayPaymentStatus => paymentStatus.toUpperCase();
  String get displayCustomerName => customerName.isNotEmpty ? customerName : 'Customer';
  String get studentName => displayCustomerName;
  DateTime get orderDate => orderPlacedAt;
  double get totalAmount => grandTotal;
  OrderStatus get status {
    switch (orderStatus) {
      case OrderModel.pendingStatus: return OrderStatus.received;
      case OrderModel.acceptedStatus: return OrderStatus.kitchenAccepted;
      case OrderModel.preparingStatus: return OrderStatus.cooking;
      case OrderModel.readyStatus: return OrderStatus.qualityCheck; // Approximation
      case OrderModel.outForDeliveryStatus: return OrderStatus.campusDispatch;
      case OrderModel.deliveredStatus: return OrderStatus.delivered;
      case OrderModel.cancelledStatus: return OrderStatus.cancelled;
      default: return OrderStatus.received;
    }
  }
  String get displayShopName => shopName.isNotEmpty ? shopName : 'Shop';
  String get displayDeliveryType => deliveryType.replaceAll('_', ' ').toUpperCase();
  String get displayPaymentMethod => paymentMethod.replaceAll('_', ' ').toUpperCase();

  bool get hasItems => items.isNotEmpty;
  bool get isPending => orderStatus == pendingStatus;
  bool get isAcceptedStatus => orderStatus == acceptedStatus;
  bool get isPreparingStatus => orderStatus == preparingStatus;
  bool get isReadyStatus => orderStatus == readyStatus;
  bool get isOutForDeliveryStatus => orderStatus == outForDeliveryStatus;
  bool get isDeliveredStatus => orderStatus == deliveredStatus;
  bool get isCancelledStatus => orderStatus == cancelledStatus;
  bool get isRefundedStatus => orderStatus == refundedStatus;

  bool get canCancel => isPending && !isAccepted;
  bool get canTrack => !isDelivered && !isCancelled && trackingNumber.isNotEmpty;
  bool get canReview => isDelivered && !isRated;
  bool get canReorder => isDelivered || isCancelled;
  bool get canDownloadInvoice => isPaid || isDelivered;
  bool get canGenerateQR => !isDelivered && !isCancelled;

  double get completionPercentage {
    if (isDelivered) return 100.0;
    if (isOutForDelivery) return 75.0;
    if (isReady) return 50.0;
    if (isPreparing) return 25.0;
    if (isAccepted) return 10.0;
    return 0.0;
  }

  String get estimatedDeliveryTime {
    if (isDelivered) return 'Delivered';
    if (isCancelled) return 'Cancelled';
    return '20-30 mins';
  }

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidItems => items.isNotEmpty && items.every((e) => e.hasValidPrice);
  bool get hasValidCustomer => userId.isNotEmpty && customerName.isNotEmpty;
  bool get hasValidPayment => paymentStatus.isNotEmpty && paymentMethod.isNotEmpty;
  bool get hasValidShop => shopId.isNotEmpty && shopName.isNotEmpty;
  bool get hasValidTotal => grandTotal >= 0;
  bool get isOrderComplete => isDelivered || isCancelled;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  OrderModel acceptOrder() {
    return copyWith(
      orderStatus: acceptedStatus,
      isAccepted: true,
      acceptedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  OrderModel startPreparing() {
    return copyWith(
      orderStatus: preparingStatus,
      isPreparing: true,
      preparingAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  OrderModel markReady() {
    return copyWith(
      orderStatus: readyStatus,
      isPreparing: false,
      isReady: true,
      readyAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  OrderModel dispatchOrder() {
    return copyWith(
      orderStatus: outForDeliveryStatus,
      isOutForDelivery: true,
      dispatchedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  OrderModel deliverOrder() {
    return copyWith(
      orderStatus: deliveredStatus,
      isOutForDelivery: false,
      isDelivered: true,
      deliveredAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  OrderModel cancelOrder(String reason) {
    return copyWith(
      orderStatus: cancelledStatus,
      isCancelled: true,
      cancellationReason: reason,
      cancelledAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  OrderModel refundOrder() {
    return copyWith(
      orderStatus: refundedStatus,
      isRefunded: true,
      paymentStatus: PaymentStatuses.refunded,
      updatedAt: DateTime.now(),
    );
  }

  OrderModel updatePaymentStatus(String status) {
    return copyWith(
      paymentStatus: status,
      isPaid: status == PaymentStatuses.paid,
      updatedAt: DateTime.now(),
    );
  }

  OrderModel updateTrackingNumber(String number) {
    return copyWith(
      trackingNumber: number,
      updatedAt: DateTime.now(),
    );
  }

  OrderModel generateInvoice(String number) {
    return copyWith(
      invoiceNumber: number,
      updatedAt: DateTime.now(),
    );
  }

  OrderModel generateQRCode(String code) {
    return copyWith(
      qrCode: code,
      updatedAt: DateTime.now(),
    );
  }

  OrderModel addOrderItem(OrderItemModel item) {
    final updatedItems = List<OrderItemModel>.from(items)..add(item);
    return copyWith(items: updatedItems).recalculateTotals();
  }

  OrderModel removeOrderItem(String itemId) {
    final updatedItems = items.where((e) => e.id != itemId).toList();
    return copyWith(items: updatedItems).recalculateTotals();
  }

  OrderModel recalculateTotals() {
    double tempSubtotal = 0.0;
    int tempTotalQuantity = 0;
    double tempDiscount = 0.0;
    double tempTax = 0.0;

    for (var item in items) {
      tempSubtotal += item.unitPrice * item.quantity;
      tempTotalQuantity += item.quantity;
      tempDiscount += item.discountAmount * item.quantity;
      tempTax += item.taxAmount * item.quantity;
    }

    final tempGrandTotal = (tempSubtotal - tempDiscount - couponDiscount + tempTax + serviceCharge + packingCharge + deliveryCharge - rewardPointsUsed);

    return copyWith(
      subtotal: tempSubtotal,
      totalItems: items.length,
      totalQuantity: tempTotalQuantity,
      discountAmount: tempDiscount,
      taxAmount: tempTax,
      grandTotal: tempGrandTotal < 0 ? 0 : tempGrandTotal,
      updatedAt: DateTime.now(),
    );
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Internal helper methods for complex calculations or formatting.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'OrderModel(id: $id, number: $orderNumber, status: $orderStatus, total: $grandTotal)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
