import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class CartItemConstants {
  static const int minimumQuantity = 1;
  static const int maximumQuantity = 99;
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing an item in the shopping cart.
class CartItemModel {
  // Fields
  final String id;
  final String cartId;
  final String productId;
  final String shopId;
  final String categoryId;
  final String productName;
  final String productDescription;
  final String productImage;
  final String productCategory;
  final String productUnit;
  final String shopName;
  final double unitPrice;
  final double originalPrice;
  final double discountPrice;
  final double taxAmount;
  final double discountAmount;
  final double totalPrice;
  final int quantity;
  final int availableStock;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final bool isSelected;
  final bool isFavorite;
  final bool isVeg;
  final bool isTodaySpecial;
  final bool isRecommended;
  final bool isCampusExclusive;
  final bool isOutOfStock;
  final String specialInstructions;
  final List<String> selectedAddons;
  final Map<String, dynamic> customization;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants accessors
  static const int minimumQuantity = CartItemConstants.minimumQuantity;
  static const int maximumQuantity = CartItemConstants.maximumQuantity;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const CartItemModel({
    required this.id,
    required this.cartId,
    required this.productId,
    required this.shopId,
    required this.categoryId,
    required this.productName,
    required this.productDescription,
    required this.productImage,
    required this.productCategory,
    required this.productUnit,
    required this.shopName,
    required this.unitPrice,
    required this.originalPrice,
    required this.discountPrice,
    required this.taxAmount,
    required this.discountAmount,
    required this.totalPrice,
    required this.quantity,
    required this.availableStock,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    required this.isSelected,
    required this.isFavorite,
    required this.isVeg,
    required this.isTodaySpecial,
    required this.isRecommended,
    required this.isCampusExclusive,
    required this.isOutOfStock,
    required this.specialInstructions,
    required this.selectedAddons,
    required this.customization,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartItemModel.empty() {
    final now = DateTime.now();
    return CartItemModel(
      id: '',
      cartId: '',
      productId: '',
      shopId: '',
      categoryId: '',
      productName: '',
      productDescription: '',
      productImage: '',
      productCategory: '',
      productUnit: '',
      shopName: '',
      unitPrice: 0.0,
      originalPrice: 0.0,
      discountPrice: 0.0,
      taxAmount: 0.0,
      discountAmount: 0.0,
      totalPrice: 0.0,
      quantity: 1,
      availableStock: 0,
      rating: 0.0,
      reviewCount: 0,
      isAvailable: false,
      isSelected: true,
      isFavorite: false,
      isVeg: false,
      isTodaySpecial: false,
      isRecommended: false,
      isCampusExclusive: false,
      isOutOfStock: true,
      specialInstructions: '',
      selectedAddons: [],
      customization: {},
      metadata: {},
      createdAt: now,
      updatedAt: now,
    );
  }

  factory CartItemModel.sample() {
    final now = DateTime.now();
    return CartItemModel(
      id: 'item_001',
      cartId: 'cart_001',
      productId: 'prod_001',
      shopId: 'shop_001',
      categoryId: 'cat_001',
      productName: 'Sample Burger',
      productDescription: 'Delicious veggie burger',
      productImage: 'https://via.placeholder.com/150',
      productCategory: 'Fast Food',
      productUnit: 'Piece',
      shopName: 'Campus Bites',
      unitPrice: 120.0,
      originalPrice: 150.0,
      discountPrice: 120.0,
      taxAmount: 5.0,
      discountAmount: 30.0,
      totalPrice: 125.0,
      quantity: 1,
      availableStock: 50,
      rating: 4.5,
      reviewCount: 100,
      isAvailable: true,
      isSelected: true,
      isFavorite: false,
      isVeg: true,
      isTodaySpecial: true,
      isRecommended: true,
      isCampusExclusive: true,
      isOutOfStock: false,
      specialInstructions: 'No onions please',
      selectedAddons: ['Extra Cheese'],
      customization: {'Spice Level': 'Medium'},
      metadata: {},
      createdAt: now,
      updatedAt: now,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  CartItemModel copyWith({
    String? id,
    String? cartId,
    String? productId,
    String? shopId,
    String? categoryId,
    String? productName,
    String? productDescription,
    String? productImage,
    String? productCategory,
    String? productUnit,
    String? shopName,
    double? unitPrice,
    double? originalPrice,
    double? discountPrice,
    double? taxAmount,
    double? discountAmount,
    double? totalPrice,
    int? quantity,
    int? availableStock,
    double? rating,
    int? reviewCount,
    bool? isAvailable,
    bool? isSelected,
    bool? isFavorite,
    bool? isVeg,
    bool? isTodaySpecial,
    bool? isRecommended,
    bool? isCampusExclusive,
    bool? isOutOfStock,
    String? specialInstructions,
    List<String>? selectedAddons,
    Map<String, dynamic>? customization,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      productId: productId ?? this.productId,
      shopId: shopId ?? this.shopId,
      categoryId: categoryId ?? this.categoryId,
      productName: productName ?? this.productName,
      productDescription: productDescription ?? this.productDescription,
      productImage: productImage ?? this.productImage,
      productCategory: productCategory ?? this.productCategory,
      productUnit: productUnit ?? this.productUnit,
      shopName: shopName ?? this.shopName,
      unitPrice: unitPrice ?? this.unitPrice,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPrice: discountPrice ?? this.discountPrice,
      taxAmount: taxAmount ?? this.taxAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      totalPrice: totalPrice ?? this.totalPrice,
      quantity: quantity ?? this.quantity,
      availableStock: availableStock ?? this.availableStock,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isAvailable: isAvailable ?? this.isAvailable,
      isSelected: isSelected ?? this.isSelected,
      isFavorite: isFavorite ?? this.isFavorite,
      isVeg: isVeg ?? this.isVeg,
      isTodaySpecial: isTodaySpecial ?? this.isTodaySpecial,
      isRecommended: isRecommended ?? this.isRecommended,
      isCampusExclusive: isCampusExclusive ?? this.isCampusExclusive,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      customization: customization ?? this.customization,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cartId': cartId,
      'productId': productId,
      'shopId': shopId,
      'categoryId': categoryId,
      'productName': productName,
      'productDescription': productDescription,
      'productImage': productImage,
      'productCategory': productCategory,
      'productUnit': productUnit,
      'shopName': shopName,
      'unitPrice': unitPrice,
      'originalPrice': originalPrice,
      'discountPrice': discountPrice,
      'taxAmount': taxAmount,
      'discountAmount': discountAmount,
      'totalPrice': totalPrice,
      'quantity': quantity,
      'availableStock': availableStock,
      'rating': rating,
      'reviewCount': reviewCount,
      'isAvailable': isAvailable,
      'isSelected': isSelected,
      'isFavorite': isFavorite,
      'isVeg': isVeg,
      'isTodaySpecial': isTodaySpecial,
      'isRecommended': isRecommended,
      'isCampusExclusive': isCampusExclusive,
      'isOutOfStock': isOutOfStock,
      'specialInstructions': specialInstructions,
      'selectedAddons': selectedAddons,
      'customization': customization,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'] ?? '',
      cartId: map['cartId'] ?? '',
      productId: map['productId'] ?? '',
      shopId: map['shopId'] ?? '',
      categoryId: map['categoryId'] ?? '',
      productName: map['productName'] ?? '',
      productDescription: map['productDescription'] ?? '',
      productImage: map['productImage'] ?? '',
      productCategory: map['productCategory'] ?? '',
      productUnit: map['productUnit'] ?? '',
      shopName: map['shopName'] ?? '',
      unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
      originalPrice: (map['originalPrice'] ?? 0.0).toDouble(),
      discountPrice: (map['discountPrice'] ?? 0.0).toDouble(),
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
      quantity: (map['quantity'] ?? 1) as int,
      availableStock: (map['availableStock'] ?? 0) as int,
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0) as int,
      isAvailable: map['isAvailable'] ?? false,
      isSelected: map['isSelected'] ?? true,
      isFavorite: map['isFavorite'] ?? false,
      isVeg: map['isVeg'] ?? false,
      isTodaySpecial: map['isTodaySpecial'] ?? false,
      isRecommended: map['isRecommended'] ?? false,
      isCampusExclusive: map['isCampusExclusive'] ?? false,
      isOutOfStock: map['isOutOfStock'] ?? true,
      specialInstructions: map['specialInstructions'] ?? '',
      selectedAddons: List<String>.from(map['selectedAddons'] ?? []),
      customization: Map<String, dynamic>.from(map['customization'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory CartItemModel.fromJson(String source) => CartItemModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static CartItemModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return CartItemModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayName => productName;
  String get displayImage => productImage;
  String get formattedPrice => '₹${unitPrice.toStringAsFixed(2)}';
  String get formattedOriginalPrice => '₹${originalPrice.toStringAsFixed(2)}';
  String get formattedDiscount => discountAmount > 0 ? '₹${discountAmount.toStringAsFixed(2)} OFF' : '';
  String get formattedQuantity => 'x$quantity';
  String get formattedRating => rating.toStringAsFixed(1);
  String get formattedTotal => '₹${finalAmount.toStringAsFixed(2)}';

  double get subtotal => unitPrice * quantity;
  double get finalAmount => (discountPrice > 0 ? discountPrice : unitPrice) * quantity + taxAmount;
  
  bool get hasDiscount => discountAmount > 0 || originalPrice > unitPrice;
  double get discountPercentage => originalPrice > 0 ? ((originalPrice - unitPrice) / originalPrice) * 100 : 0.0;
  
  bool get canIncreaseQuantity => quantity < maximumQuantity && quantity < availableStock;
  bool get canDecreaseQuantity => quantity > minimumQuantity;
  bool get isLowStock => availableStock > 0 && availableStock < 5;
  
  bool get hasCustomizations => customization.isNotEmpty;
  bool get hasAddons => selectedAddons.isNotEmpty;
  bool get isPurchasable => isAvailable && !isOutOfStock && availableStock >= quantity;

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidProduct => productId.isNotEmpty && productName.isNotEmpty;
  bool get hasValidQuantity => quantity >= minimumQuantity && quantity <= maximumQuantity;
  bool get hasValidPrice => unitPrice >= 0;
  bool get hasStock => availableStock >= quantity && !isOutOfStock;
  bool get canCheckout => isPurchasable && hasValidQuantity && isSelected;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  CartItemModel increaseQuantity() {
    if (!canIncreaseQuantity) return this;
    final newQty = quantity + 1;
    return updateQuantity(newQty);
  }

  CartItemModel decreaseQuantity() {
    if (!canDecreaseQuantity) return this;
    final newQty = quantity - 1;
    return updateQuantity(newQty);
  }

  CartItemModel updateQuantity(int newQuantity) {
    final validatedQty = newQuantity.clamp(minimumQuantity, maximumQuantity);
    final newTotalPrice = (discountPrice > 0 ? discountPrice : unitPrice) * validatedQty + taxAmount;
    return copyWith(
      quantity: validatedQty,
      totalPrice: newTotalPrice,
      updatedAt: DateTime.now(),
    );
  }

  CartItemModel toggleSelection() {
    return copyWith(isSelected: !isSelected, updatedAt: DateTime.now());
  }

  CartItemModel toggleFavorite() {
    return copyWith(isFavorite: !isFavorite, updatedAt: DateTime.now());
  }

  CartItemModel applyDiscount(double amount) {
    final newUnitPrice = unitPrice - amount;
    return copyWith(
      discountAmount: amount,
      discountPrice: newUnitPrice,
      totalPrice: newUnitPrice * quantity + taxAmount,
      updatedAt: DateTime.now(),
    );
  }

  CartItemModel removeDiscount() {
    return copyWith(
      discountAmount: 0.0,
      discountPrice: 0.0,
      totalPrice: unitPrice * quantity + taxAmount,
      updatedAt: DateTime.now(),
    );
  }

  CartItemModel updateInstructions(String instructions) {
    return copyWith(specialInstructions: instructions, updatedAt: DateTime.now());
  }

  CartItemModel addAddon(String addon) {
    if (selectedAddons.contains(addon)) return this;
    return copyWith(
      selectedAddons: [...selectedAddons, addon],
      updatedAt: DateTime.now(),
    );
  }

  CartItemModel removeAddon(String addon) {
    return copyWith(
      selectedAddons: selectedAddons.where((a) => a != addon).toList(),
      updatedAt: DateTime.now(),
    );
  }

  CartItemModel clearAddons() {
    return copyWith(selectedAddons: [], updatedAt: DateTime.now());
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Private helper logic is minimal as calculations are mostly within getters or methods.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'CartItemModel(id: $id, product: $productName, quantity: $quantity, total: $totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItemModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
