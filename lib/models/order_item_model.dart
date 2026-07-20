import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class OrderItemConstants {
  static const int minimumQuantity = 1;
  static const int maximumQuantity = 99;
  static const String foodType = 'food';
  static const String juiceType = 'juice';
  static const String stationeryType = 'stationery';
  static const String giftType = 'gift';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing an item within an order in the KSCOS system.
class OrderItemModel {
  // Fields
  final String id;
  final String orderId;
  final String productId;
  final String shopId;
  final String categoryId;
  final String productName;
  final String shortName;
  final String description;
  final String productImage;
  final List<String> galleryImages;
  final String categoryName;
  final String shopName;
  final String unit;
  final double unitPrice;
  final double originalPrice;
  final double sellingPrice;
  final double discountAmount;
  final double taxAmount;
  final double subtotal;
  final double totalPrice;
  final int quantity;
  final int calories;
  final int protein;
  final int preparedQuantity;
  final int deliveredQuantity;
  final double rating;
  final int reviewCount;
  final bool isVeg;
  final bool isAvailable;
  final bool isPrepared;
  final bool isPacked;
  final bool isDispatched;
  final bool isDelivered;
  final bool isCancelled;
  final bool isRefunded;
  final bool isFavorite;
  final bool isCampusSpecial;
  final bool isTodaySpecial;
  final bool isCustomizable;
  final String preparationTime;
  final String specialInstructions;
  final String kitchenNotes;
  final List<String> selectedAddons;
  final Map<String, dynamic> customization;
  final Map<String, dynamic> nutrition;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants
  static const int minimumQuantity = OrderItemConstants.minimumQuantity;
  static const int maximumQuantity = OrderItemConstants.maximumQuantity;
  static const String foodType = OrderItemConstants.foodType;
  static const String juiceType = OrderItemConstants.juiceType;
  static const String stationeryType = OrderItemConstants.stationeryType;
  static const String giftType = OrderItemConstants.giftType;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.shopId,
    required this.categoryId,
    required this.productName,
    required this.shortName,
    required this.description,
    required this.productImage,
    required this.galleryImages,
    required this.categoryName,
    required this.shopName,
    required this.unit,
    required this.unitPrice,
    required this.originalPrice,
    required this.sellingPrice,
    required this.discountAmount,
    required this.taxAmount,
    required this.subtotal,
    required this.totalPrice,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.preparedQuantity,
    required this.deliveredQuantity,
    required this.rating,
    required this.reviewCount,
    required this.isVeg,
    required this.isAvailable,
    required this.isPrepared,
    required this.isPacked,
    required this.isDispatched,
    required this.isDelivered,
    required this.isCancelled,
    required this.isRefunded,
    required this.isFavorite,
    required this.isCampusSpecial,
    required this.isTodaySpecial,
    required this.isCustomizable,
    required this.preparationTime,
    required this.specialInstructions,
    required this.kitchenNotes,
    required this.selectedAddons,
    required this.customization,
    required this.nutrition,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderItemModel.empty() {
    final now = DateTime.now();
    return OrderItemModel(
      id: '',
      orderId: '',
      productId: '',
      shopId: '',
      categoryId: '',
      productName: '',
      shortName: '',
      description: '',
      productImage: '',
      galleryImages: [],
      categoryName: '',
      shopName: '',
      unit: '',
      unitPrice: 0.0,
      originalPrice: 0.0,
      sellingPrice: 0.0,
      discountAmount: 0.0,
      taxAmount: 0.0,
      subtotal: 0.0,
      totalPrice: 0.0,
      quantity: 0,
      calories: 0,
      protein: 0,
      preparedQuantity: 0,
      deliveredQuantity: 0,
      rating: 0.0,
      reviewCount: 0,
      isVeg: false,
      isAvailable: true,
      isPrepared: false,
      isPacked: false,
      isDispatched: false,
      isDelivered: false,
      isCancelled: false,
      isRefunded: false,
      isFavorite: false,
      isCampusSpecial: false,
      isTodaySpecial: false,
      isCustomizable: false,
      preparationTime: '15 mins',
      specialInstructions: '',
      kitchenNotes: '',
      selectedAddons: [],
      customization: {},
      nutrition: {},
      metadata: {},
      createdAt: now,
      updatedAt: now,
    );
  }

  factory OrderItemModel.sample() {
    final now = DateTime.now();
    return OrderItemModel.empty().copyWith(
      id: 'item_001',
      productName: 'Sample Product',
      unitPrice: 100.0,
      quantity: 2,
      totalPrice: 200.0,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory OrderItemModel.food() {
    return OrderItemModel.empty().copyWith(
      categoryName: foodType,
      isVeg: true,
    );
  }

  factory OrderItemModel.juice() {
    return OrderItemModel.empty().copyWith(
      categoryName: juiceType,
    );
  }

  factory OrderItemModel.stationery() {
    return OrderItemModel.empty().copyWith(
      categoryName: stationeryType,
    );
  }

  factory OrderItemModel.gift() {
    return OrderItemModel.empty().copyWith(
      categoryName: giftType,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  OrderItemModel copyWith({
    String? id,
    String? orderId,
    String? productId,
    String? shopId,
    String? categoryId,
    String? productName,
    String? shortName,
    String? description,
    String? productImage,
    List<String>? galleryImages,
    String? categoryName,
    String? shopName,
    String? unit,
    double? unitPrice,
    double? originalPrice,
    double? sellingPrice,
    double? discountAmount,
    double? taxAmount,
    double? subtotal,
    double? totalPrice,
    int? quantity,
    int? calories,
    int? protein,
    int? preparedQuantity,
    int? deliveredQuantity,
    double? rating,
    int? reviewCount,
    bool? isVeg,
    bool? isAvailable,
    bool? isPrepared,
    bool? isPacked,
    bool? isDispatched,
    bool? isDelivered,
    bool? isCancelled,
    bool? isRefunded,
    bool? isFavorite,
    bool? isCampusSpecial,
    bool? isTodaySpecial,
    bool? isCustomizable,
    String? preparationTime,
    String? specialInstructions,
    String? kitchenNotes,
    List<String>? selectedAddons,
    Map<String, dynamic>? customization,
    Map<String, dynamic>? nutrition,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderItemModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      shopId: shopId ?? this.shopId,
      categoryId: categoryId ?? this.categoryId,
      productName: productName ?? this.productName,
      shortName: shortName ?? this.shortName,
      description: description ?? this.description,
      productImage: productImage ?? this.productImage,
      galleryImages: galleryImages ?? this.galleryImages,
      categoryName: categoryName ?? this.categoryName,
      shopName: shopName ?? this.shopName,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      originalPrice: originalPrice ?? this.originalPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      subtotal: subtotal ?? this.subtotal,
      totalPrice: totalPrice ?? this.totalPrice,
      quantity: quantity ?? this.quantity,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      preparedQuantity: preparedQuantity ?? this.preparedQuantity,
      deliveredQuantity: deliveredQuantity ?? this.deliveredQuantity,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isVeg: isVeg ?? this.isVeg,
      isAvailable: isAvailable ?? this.isAvailable,
      isPrepared: isPrepared ?? this.isPrepared,
      isPacked: isPacked ?? this.isPacked,
      isDispatched: isDispatched ?? this.isDispatched,
      isDelivered: isDelivered ?? this.isDelivered,
      isCancelled: isCancelled ?? this.isCancelled,
      isRefunded: isRefunded ?? this.isRefunded,
      isFavorite: isFavorite ?? this.isFavorite,
      isCampusSpecial: isCampusSpecial ?? this.isCampusSpecial,
      isTodaySpecial: isTodaySpecial ?? this.isTodaySpecial,
      isCustomizable: isCustomizable ?? this.isCustomizable,
      preparationTime: preparationTime ?? this.preparationTime,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      kitchenNotes: kitchenNotes ?? this.kitchenNotes,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      customization: customization ?? this.customization,
      nutrition: nutrition ?? this.nutrition,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'productId': productId,
      'shopId': shopId,
      'categoryId': categoryId,
      'productName': productName,
      'shortName': shortName,
      'description': description,
      'productImage': productImage,
      'galleryImages': galleryImages,
      'categoryName': categoryName,
      'shopName': shopName,
      'unit': unit,
      'unitPrice': unitPrice,
      'originalPrice': originalPrice,
      'sellingPrice': sellingPrice,
      'discountAmount': discountAmount,
      'taxAmount': taxAmount,
      'subtotal': subtotal,
      'totalPrice': totalPrice,
      'quantity': quantity,
      'calories': calories,
      'protein': protein,
      'preparedQuantity': preparedQuantity,
      'deliveredQuantity': deliveredQuantity,
      'rating': rating,
      'reviewCount': reviewCount,
      'isVeg': isVeg,
      'isAvailable': isAvailable,
      'isPrepared': isPrepared,
      'isPacked': isPacked,
      'isDispatched': isDispatched,
      'isDelivered': isDelivered,
      'isCancelled': isCancelled,
      'isRefunded': isRefunded,
      'isFavorite': isFavorite,
      'isCampusSpecial': isCampusSpecial,
      'isTodaySpecial': isTodaySpecial,
      'isCustomizable': isCustomizable,
      'preparationTime': preparationTime,
      'specialInstructions': specialInstructions,
      'kitchenNotes': kitchenNotes,
      'selectedAddons': selectedAddons,
      'customization': customization,
      'nutrition': nutrition,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'] ?? '',
      orderId: map['orderId'] ?? '',
      productId: map['productId'] ?? '',
      shopId: map['shopId'] ?? '',
      categoryId: map['categoryId'] ?? '',
      productName: map['productName'] ?? '',
      shortName: map['shortName'] ?? '',
      description: map['description'] ?? '',
      productImage: map['productImage'] ?? '',
      galleryImages: List<String>.from(map['galleryImages'] ?? []),
      categoryName: map['categoryName'] ?? '',
      shopName: map['shopName'] ?? '',
      unit: map['unit'] ?? '',
      unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
      originalPrice: (map['originalPrice'] ?? 0.0).toDouble(),
      sellingPrice: (map['sellingPrice'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
      quantity: (map['quantity'] ?? 0) as int,
      calories: (map['calories'] ?? 0) as int,
      protein: (map['protein'] ?? 0) as int,
      preparedQuantity: (map['preparedQuantity'] ?? 0) as int,
      deliveredQuantity: (map['deliveredQuantity'] ?? 0) as int,
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0) as int,
      isVeg: map['isVeg'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      isPrepared: map['isPrepared'] ?? false,
      isPacked: map['isPacked'] ?? false,
      isDispatched: map['isDispatched'] ?? false,
      isDelivered: map['isDelivered'] ?? false,
      isCancelled: map['isCancelled'] ?? false,
      isRefunded: map['isRefunded'] ?? false,
      isFavorite: map['isFavorite'] ?? false,
      isCampusSpecial: map['isCampusSpecial'] ?? false,
      isTodaySpecial: map['isTodaySpecial'] ?? false,
      isCustomizable: map['isCustomizable'] ?? false,
      preparationTime: map['preparationTime'] ?? '',
      specialInstructions: map['specialInstructions'] ?? '',
      kitchenNotes: map['kitchenNotes'] ?? '',
      selectedAddons: List<String>.from(map['selectedAddons'] ?? []),
      customization: Map<String, dynamic>.from(map['customization'] ?? {}),
      nutrition: Map<String, dynamic>.from(map['nutrition'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderItemModel.fromJson(String source) =>
      OrderItemModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static OrderItemModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return OrderItemModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayName => shortName.isNotEmpty ? shortName : productName;
  String get name => productName;
  String get imageUrl => productImage;
  double get price => unitPrice;
  String get displayImage => productImage;
  String get primaryImage => productImage;

  String get formattedPrice => '₹${sellingPrice.toStringAsFixed(2)}';
  String get formattedSubtotal => '₹${subtotal.toStringAsFixed(2)}';
  String get formattedTotal => '₹${totalPrice.toStringAsFixed(2)}';
  String get formattedRating => rating.toStringAsFixed(1);
  String get formattedQuantity => 'x$quantity';
  String get formattedPreparationTime => preparationTime;

  double get discountPercentage => originalPrice > 0
      ? ((originalPrice - sellingPrice) / originalPrice) * 100
      : 0.0;
  double get discountValue => originalPrice - sellingPrice;

  bool get hasDiscount => originalPrice > sellingPrice;
  bool get hasGallery => galleryImages.isNotEmpty;
  bool get hasAddons => selectedAddons.isNotEmpty;
  bool get hasCustomization => customization.isNotEmpty;
  bool get hasInstructions => specialInstructions.isNotEmpty;

  bool get isReady => isPrepared && isPacked;
  bool get isCompleted => isDelivered;
  bool get isPending => !isPrepared && !isCancelled;
  bool get isProcessing => isPrepared && !isDelivered && !isCancelled;
  bool get isActive => !isDelivered && !isCancelled;

  bool get canReview => isDelivered && !isCancelled;
  bool get canReorder => isDelivered || isCancelled;
  bool get canCancel => !isPrepared && !isDispatched && !isDelivered && !isCancelled;

  String get stockStatus => isAvailable ? 'Available' : 'Out of Stock';
  String get preparationStatus => isPrepared ? 'Prepared' : 'In Kitchen';
  String get deliveryStatus => isDelivered
      ? 'Delivered'
      : (isDispatched ? 'Dispatched' : (isPacked ? 'Packed' : 'Pending'));

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidName => productName.isNotEmpty;
  bool get hasValidPrice => sellingPrice >= 0;
  bool get hasValidQuantity => quantity > 0;
  bool get hasValidImage => productImage.isNotEmpty;
  bool get hasValidShop => shopId.isNotEmpty && shopName.isNotEmpty;
  bool get canPurchase => isAvailable && hasValidPrice && hasValidQuantity;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  OrderItemModel increaseQuantity() {
    final newQty = quantity + 1;
    return updateQuantity(newQty);
  }

  OrderItemModel decreaseQuantity() {
    if (quantity <= 1) return this;
    final newQty = quantity - 1;
    return updateQuantity(newQty);
  }

  OrderItemModel updateQuantity(int newQuantity) {
    final validatedQty = newQuantity.clamp(minimumQuantity, maximumQuantity);
    final newSubtotal = sellingPrice * validatedQty;
    final newTotal = newSubtotal + (taxAmount * validatedQty);
    return copyWith(
      quantity: validatedQty,
      subtotal: newSubtotal,
      totalPrice: newTotal,
      updatedAt: DateTime.now(),
    );
  }

  OrderItemModel markPrepared() => copyWith(isPrepared: true, updatedAt: DateTime.now());
  OrderItemModel markPacked() => copyWith(isPacked: true, updatedAt: DateTime.now());
  OrderItemModel markDispatched() => copyWith(isDispatched: true, updatedAt: DateTime.now());
  OrderItemModel markDelivered() => copyWith(isDelivered: true, updatedAt: DateTime.now());
  OrderItemModel markCancelled() => copyWith(isCancelled: true, updatedAt: DateTime.now());
  OrderItemModel markRefunded() => copyWith(isRefunded: true, updatedAt: DateTime.now());

  OrderItemModel toggleFavorite() => copyWith(isFavorite: !isFavorite, updatedAt: DateTime.now());

  OrderItemModel applyDiscount(double amount) {
    final newSellingPrice = unitPrice - amount;
    return copyWith(
      discountAmount: amount,
      sellingPrice: newSellingPrice,
      subtotal: newSellingPrice * quantity,
      totalPrice: (newSellingPrice + taxAmount) * quantity,
      updatedAt: DateTime.now(),
    );
  }

  OrderItemModel removeDiscount() {
    return copyWith(
      discountAmount: 0.0,
      sellingPrice: unitPrice,
      subtotal: unitPrice * quantity,
      totalPrice: (unitPrice + taxAmount) * quantity,
      updatedAt: DateTime.now(),
    );
  }

  OrderItemModel updateInstructions(String instructions) {
    return copyWith(specialInstructions: instructions, updatedAt: DateTime.now());
  }

  OrderItemModel addAddon(String addon) {
    if (selectedAddons.contains(addon)) return this;
    return copyWith(
      selectedAddons: [...selectedAddons, addon],
      updatedAt: DateTime.now(),
    );
  }

  OrderItemModel removeAddon(String addon) {
    return copyWith(
      selectedAddons: selectedAddons.where((a) => a != addon).toList(),
      updatedAt: DateTime.now(),
    );
  }

  OrderItemModel clearAddons() {
    return copyWith(selectedAddons: [], updatedAt: DateTime.now());
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Internal calculations are handled in utility methods for consistency.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'OrderItemModel(id: $id, product: $productName, quantity: $quantity, total: $totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderItemModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
