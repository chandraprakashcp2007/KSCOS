import 'dart:convert';
import 'cart_item_model.dart';

// ====================================================
// CONSTANTS
// ====================================================

class CartConstants {
  static const String defaultCurrency = '₹';
  static const double minimumOrderAmount = 0.0;
  static const int maximumCartItems = 50;
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a user's shopping cart.
class CartModel {
  // Fields
  final String id;
  final String userId;
  final String studentId;
  final String shopId;
  final String shopName;
  final String couponCode;
  final String deliveryType;
  final String paymentMethod;
  final String currency;
  final List<CartItemModel> items;
  final int totalItems;
  final int totalQuantity;
  final double subtotal;
  final double discountAmount;
  final double couponDiscount;
  final double taxAmount;
  final double serviceCharge;
  final double deliveryCharge;
  final double packingCharge;
  final double grandTotal;
  final double walletUsed;
  final double rewardPointsUsed;
  final double rewardPointsEarned;
  final bool isActive;
  final bool isCheckedOut;
  final bool isSynced;
  final bool isCampusDelivery;
  final bool isSelfPickup;
  final bool hasCoupon;
  final bool hasWalletPayment;
  final bool hasRewardPoints;
  final String specialInstructions;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants accessors
  static const String defaultCurrency = CartConstants.defaultCurrency;
  static const double minimumOrderAmount = CartConstants.minimumOrderAmount;
  static const int maximumCartItems = CartConstants.maximumCartItems;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const CartModel({
    required this.id,
    required this.userId,
    required this.studentId,
    required this.shopId,
    required this.shopName,
    required this.couponCode,
    required this.deliveryType,
    required this.paymentMethod,
    required this.currency,
    required this.items,
    required this.totalItems,
    required this.totalQuantity,
    required this.subtotal,
    required this.discountAmount,
    required this.couponDiscount,
    required this.taxAmount,
    required this.serviceCharge,
    required this.deliveryCharge,
    required this.packingCharge,
    required this.grandTotal,
    required this.walletUsed,
    required this.rewardPointsUsed,
    required this.rewardPointsEarned,
    required this.isActive,
    required this.isCheckedOut,
    required this.isSynced,
    required this.isCampusDelivery,
    required this.isSelfPickup,
    required this.hasCoupon,
    required this.hasWalletPayment,
    required this.hasRewardPoints,
    required this.specialInstructions,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartModel.empty() {
    final now = DateTime.now();
    return CartModel(
      id: '',
      userId: '',
      studentId: '',
      shopId: '',
      shopName: '',
      couponCode: '',
      deliveryType: 'PICKUP',
      paymentMethod: 'CASH',
      currency: defaultCurrency,
      items: [],
      totalItems: 0,
      totalQuantity: 0,
      subtotal: 0.0,
      discountAmount: 0.0,
      couponDiscount: 0.0,
      taxAmount: 0.0,
      serviceCharge: 0.0,
      deliveryCharge: 0.0,
      packingCharge: 0.0,
      grandTotal: 0.0,
      walletUsed: 0.0,
      rewardPointsUsed: 0.0,
      rewardPointsEarned: 0.0,
      isActive: true,
      isCheckedOut: false,
      isSynced: false,
      isCampusDelivery: false,
      isSelfPickup: true,
      hasCoupon: false,
      hasWalletPayment: false,
      hasRewardPoints: false,
      specialInstructions: '',
      metadata: {},
      createdAt: now,
      updatedAt: now,
    );
  }

  factory CartModel.sample() {
    final now = DateTime.now();
    final sampleItems = [CartItemModel.sample()];
    return CartModel.empty().copyWith(
      id: 'cart_001',
      userId: 'user_001',
      shopId: 'shop_001',
      shopName: 'Campus Bites',
      items: sampleItems,
    ).calculateTotals();
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  CartModel copyWith({
    String? id,
    String? userId,
    String? studentId,
    String? shopId,
    String? shopName,
    String? couponCode,
    String? deliveryType,
    String? paymentMethod,
    String? currency,
    List<CartItemModel>? items,
    int? totalItems,
    int? totalQuantity,
    double? subtotal,
    double? discountAmount,
    double? couponDiscount,
    double? taxAmount,
    double? serviceCharge,
    double? deliveryCharge,
    double? packingCharge,
    double? grandTotal,
    double? walletUsed,
    double? rewardPointsUsed,
    double? rewardPointsEarned,
    bool? isActive,
    bool? isCheckedOut,
    bool? isSynced,
    bool? isCampusDelivery,
    bool? isSelfPickup,
    bool? hasCoupon,
    bool? hasWalletPayment,
    bool? hasRewardPoints,
    String? specialInstructions,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CartModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      couponCode: couponCode ?? this.couponCode,
      deliveryType: deliveryType ?? this.deliveryType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      currency: currency ?? this.currency,
      items: items ?? this.items,
      totalItems: totalItems ?? this.totalItems,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      couponDiscount: couponDiscount ?? this.couponDiscount,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      packingCharge: packingCharge ?? this.packingCharge,
      grandTotal: grandTotal ?? this.grandTotal,
      walletUsed: walletUsed ?? this.walletUsed,
      rewardPointsUsed: rewardPointsUsed ?? this.rewardPointsUsed,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      isActive: isActive ?? this.isActive,
      isCheckedOut: isCheckedOut ?? this.isCheckedOut,
      isSynced: isSynced ?? this.isSynced,
      isCampusDelivery: isCampusDelivery ?? this.isCampusDelivery,
      isSelfPickup: isSelfPickup ?? this.isSelfPickup,
      hasCoupon: hasCoupon ?? this.hasCoupon,
      hasWalletPayment: hasWalletPayment ?? this.hasWalletPayment,
      hasRewardPoints: hasRewardPoints ?? this.hasRewardPoints,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'studentId': studentId,
      'shopId': shopId,
      'shopName': shopName,
      'couponCode': couponCode,
      'deliveryType': deliveryType,
      'paymentMethod': paymentMethod,
      'currency': currency,
      'items': items.map((x) => x.toMap()).toList(),
      'totalItems': totalItems,
      'totalQuantity': totalQuantity,
      'subtotal': subtotal,
      'discountAmount': discountAmount,
      'couponDiscount': couponDiscount,
      'taxAmount': taxAmount,
      'serviceCharge': serviceCharge,
      'deliveryCharge': deliveryCharge,
      'packingCharge': packingCharge,
      'grandTotal': grandTotal,
      'walletUsed': walletUsed,
      'rewardPointsUsed': rewardPointsUsed,
      'rewardPointsEarned': rewardPointsEarned,
      'isActive': isActive,
      'isCheckedOut': isCheckedOut,
      'isSynced': isSynced,
      'isCampusDelivery': isCampusDelivery,
      'isSelfPickup': isSelfPickup,
      'hasCoupon': hasCoupon,
      'hasWalletPayment': hasWalletPayment,
      'hasRewardPoints': hasRewardPoints,
      'specialInstructions': specialInstructions,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CartModel.fromMap(Map<String, dynamic> map) {
    return CartModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      shopId: map['shopId'] ?? '',
      shopName: map['shopName'] ?? '',
      couponCode: map['couponCode'] ?? '',
      deliveryType: map['deliveryType'] ?? 'PICKUP',
      paymentMethod: map['paymentMethod'] ?? 'CASH',
      currency: map['currency'] ?? defaultCurrency,
      items: List<CartItemModel>.from(map['items']?.map((x) => CartItemModel.fromMap(x)) ?? []),
      totalItems: (map['totalItems'] ?? 0) as int,
      totalQuantity: (map['totalQuantity'] ?? 0) as int,
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      couponDiscount: (map['couponDiscount'] ?? 0.0).toDouble(),
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      serviceCharge: (map['serviceCharge'] ?? 0.0).toDouble(),
      deliveryCharge: (map['deliveryCharge'] ?? 0.0).toDouble(),
      packingCharge: (map['packingCharge'] ?? 0.0).toDouble(),
      grandTotal: (map['grandTotal'] ?? 0.0).toDouble(),
      walletUsed: (map['walletUsed'] ?? 0.0).toDouble(),
      rewardPointsUsed: (map['rewardPointsUsed'] ?? 0.0).toDouble(),
      rewardPointsEarned: (map['rewardPointsEarned'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      isCheckedOut: map['isCheckedOut'] ?? false,
      isSynced: map['isSynced'] ?? false,
      isCampusDelivery: map['isCampusDelivery'] ?? false,
      isSelfPickup: map['isSelfPickup'] ?? true,
      hasCoupon: map['hasCoupon'] ?? false,
      hasWalletPayment: map['hasWalletPayment'] ?? false,
      hasRewardPoints: map['hasRewardPoints'] ?? false,
      specialInstructions: map['specialInstructions'] ?? '',
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory CartModel.fromJson(String source) => CartModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static CartModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return CartModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get formattedSubtotal => '$currency${subtotal.toStringAsFixed(2)}';
  String get formattedGrandTotal => '$currency${grandTotal.toStringAsFixed(2)}';
  String get formattedDiscount => '-$currency${(discountAmount + couponDiscount).toStringAsFixed(2)}';
  String get formattedTax => '$currency${taxAmount.toStringAsFixed(2)}';
  String get formattedDeliveryCharge => '$currency${deliveryCharge.toStringAsFixed(2)}';
  String get formattedPackingCharge => '$currency${packingCharge.toStringAsFixed(2)}';
  String get formattedWalletUsed => '-$currency${walletUsed.toStringAsFixed(2)}';
  String get formattedRewardPoints => rewardPointsEarned.toStringAsFixed(0);

  String get formattedItemCount => '$totalItems Items';
  String get formattedQuantity => '$totalQuantity Qty';

  bool get hasItems => items.isNotEmpty;
  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  bool get canCheckout => isNotEmpty && isActive && !isCheckedOut && grandTotal >= minimumOrderAmount;

  String get displayShop => shopName.isNotEmpty ? shopName : 'No shop selected';
  String get displayPaymentMethod => paymentMethod.replaceAll('_', ' ').toUpperCase();
  String get displayDeliveryType => deliveryType.replaceAll('_', ' ').toUpperCase();

  double get totalSavings => discountAmount + couponDiscount + walletUsed;
  double get finalAmount => grandTotal - walletUsed;
  double get averageItemPrice => totalQuantity > 0 ? subtotal / totalQuantity : 0.0;

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidItems => items.every((item) => item.canCheckout);
  bool get hasValidTotals => grandTotal >= 0 && subtotal >= 0;
  bool get hasValidShop => shopId.isNotEmpty && shopName.isNotEmpty;
  bool get hasValidUser => userId.isNotEmpty;
  bool get canPlaceOrder => canCheckout && hasValidItems && hasValidShop && hasValidUser;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  CartModel addItem(CartItemModel newItem) {
    if (items.length >= maximumCartItems) return this;
    
    // If shop changes, clear and add new item (assuming single shop cart)
    if (shopId.isNotEmpty && shopId != newItem.shopId) {
      return CartModel.empty().copyWith(
        id: id,
        userId: userId,
        studentId: studentId,
        shopId: newItem.shopId,
        shopName: newItem.shopName,
        items: [newItem],
      ).calculateTotals();
    }

    final index = items.indexWhere((item) => item.productId == newItem.productId);
    final updatedItems = List<CartItemModel>.from(items);

    if (index != -1) {
      updatedItems[index] = updatedItems[index].updateQuantity(updatedItems[index].quantity + newItem.quantity);
    } else {
      updatedItems.add(newItem);
    }

    return copyWith(
      items: updatedItems,
      shopId: newItem.shopId,
      shopName: newItem.shopName,
    ).calculateTotals();
  }

  CartModel removeItem(String productId) {
    final updatedItems = items.where((item) => item.productId != productId).toList();
    if (updatedItems.isEmpty) {
      return CartModel.empty().copyWith(
        id: id,
        userId: userId,
        studentId: studentId,
      );
    }
    return copyWith(items: updatedItems).calculateTotals();
  }

  CartModel clearCart() {
    return CartModel.empty().copyWith(
      id: id,
      userId: userId,
      studentId: studentId,
    );
  }

  CartModel increaseQuantity(String productId) {
    final index = items.indexWhere((item) => item.productId == productId);
    if (index == -1) return this;
    
    final updatedItems = List<CartItemModel>.from(items);
    updatedItems[index] = updatedItems[index].increaseQuantity();
    
    return copyWith(items: updatedItems).calculateTotals();
  }

  CartModel decreaseQuantity(String productId) {
    final index = items.indexWhere((item) => item.productId == productId);
    if (index == -1) return this;
    
    final updatedItems = List<CartItemModel>.from(items);
    if (updatedItems[index].quantity <= 1) {
      return removeItem(productId);
    }
    
    updatedItems[index] = updatedItems[index].decreaseQuantity();
    return copyWith(items: updatedItems).calculateTotals();
  }

  CartModel updateItem(CartItemModel updatedItem) {
    final index = items.indexWhere((item) => item.productId == updatedItem.productId);
    if (index == -1) return addItem(updatedItem);
    
    final updatedItems = List<CartItemModel>.from(items);
    updatedItems[index] = updatedItem;
    
    return copyWith(items: updatedItems).calculateTotals();
  }

  CartModel applyCoupon(String code, double discount) {
    return copyWith(
      couponCode: code,
      couponDiscount: discount,
      hasCoupon: true,
    ).calculateTotals();
  }

  CartModel removeCoupon() {
    return copyWith(
      couponCode: '',
      couponDiscount: 0.0,
      hasCoupon: false,
    ).calculateTotals();
  }

  CartModel applyWallet(double amount) {
    return copyWith(
      walletUsed: amount,
      hasWalletPayment: amount > 0,
    ).calculateTotals();
  }

  CartModel removeWallet() {
    return copyWith(
      walletUsed: 0.0,
      hasWalletPayment: false,
    ).calculateTotals();
  }

  CartModel applyRewardPoints(double points) {
    return copyWith(
      rewardPointsUsed: points,
      hasRewardPoints: points > 0,
    ).calculateTotals();
  }

  CartModel removeRewardPoints() {
    return copyWith(
      rewardPointsUsed: 0.0,
      hasRewardPoints: false,
    ).calculateTotals();
  }

  CartModel calculateTotals() {
    double tempSubtotal = 0.0;
    int tempTotalQuantity = 0;
    double tempDiscountAmount = 0.0;
    double tempTaxAmount = 0.0;

    for (var item in items) {
      if (item.isSelected) {
        tempSubtotal += item.unitPrice * item.quantity;
        tempTotalQuantity += item.quantity;
        tempDiscountAmount += item.discountAmount * item.quantity;
        tempTaxAmount += item.taxAmount * item.quantity;
      }
    }

    final tempGrandTotal = (tempSubtotal - tempDiscountAmount - couponDiscount + tempTaxAmount + serviceCharge + deliveryCharge + packingCharge - rewardPointsUsed);

    return copyWith(
      subtotal: tempSubtotal,
      totalItems: items.length,
      totalQuantity: tempTotalQuantity,
      discountAmount: tempDiscountAmount,
      taxAmount: tempTaxAmount,
      grandTotal: tempGrandTotal < 0 ? 0 : tempGrandTotal,
      updatedAt: DateTime.now(),
    );
  }

  CartModel markCheckedOut() {
    return copyWith(isCheckedOut: true, isActive: false, updatedAt: DateTime.now());
  }

  CartModel markSynced() {
    return copyWith(isSynced: true, updatedAt: DateTime.now());
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Formatting helpers or internal calculation logic can be placed here.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'CartModel(id: $id, user: $userId, shop: $shopName, total: $grandTotal)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
