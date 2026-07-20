import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class ProductCategories {
  static const String food = 'food';
  static const String juice = 'juice';
  static const String stationery = 'stationery';
  static const String gift = 'gift';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a product in the KSCOS system.
class ProductModel {
  // Fields
  final String id;
  final String shopId;
  final String categoryId;
  final String name;
  final String shortName;
  final String description;
  final String shortDescription;
  final String image;
  final List<String> galleryImages;
  final double price;
  final double originalPrice;
  final double discountPrice;
  final double discountPercentage;
  final double rating;
  final int reviewCount;
  final int stock;
  final int soldCount;
  final bool isAvailable;
  final bool isVeg;
  final bool isPopular;
  final bool isRecommended;
  final bool isFeatured;
  final bool isBestSeller;
  final bool isTrending;
  final bool isFavorite;
  final bool isNewArrival;
  final bool isLimitedOffer;
  final bool isOutOfStock;
  final bool isTodaySpecial;
  final bool isCampusExclusive;
  final String unit;
  final String brand;
  final String category;
  final String subCategory;
  final String shopName;
  final String preparationTime;
  final String calories;
  final String ingredients;
  final String allergens;
  final List<String> tags;
  final Map<String, dynamic> nutrition;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants
  static const String foodCategory = ProductCategories.food;
  static const String juiceCategory = ProductCategories.juice;
  static const String stationeryCategory = ProductCategories.stationery;
  static const String giftCategory = ProductCategories.gift;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const ProductModel({
    required this.id,
    required this.shopId,
    required this.categoryId,
    required this.name,
    required this.shortName,
    required this.description,
    required this.shortDescription,
    required this.image,
    required this.galleryImages,
    required this.price,
    required this.originalPrice,
    required this.discountPrice,
    required this.discountPercentage,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.soldCount,
    required this.isAvailable,
    required this.isVeg,
    required this.isPopular,
    required this.isRecommended,
    required this.isFeatured,
    required this.isBestSeller,
    required this.isTrending,
    required this.isFavorite,
    required this.isNewArrival,
    required this.isLimitedOffer,
    required this.isOutOfStock,
    required this.isTodaySpecial,
    required this.isCampusExclusive,
    required this.unit,
    required this.brand,
    required this.category,
    required this.subCategory,
    required this.shopName,
    required this.preparationTime,
    required this.calories,
    required this.ingredients,
    required this.allergens,
    required this.tags,
    required this.nutrition,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.empty() {
    final now = DateTime.now();
    return ProductModel(
      id: '',
      shopId: '',
      categoryId: '',
      name: '',
      shortName: '',
      description: '',
      shortDescription: '',
      image: '',
      galleryImages: [],
      price: 0.0,
      originalPrice: 0.0,
      discountPrice: 0.0,
      discountPercentage: 0.0,
      rating: 0.0,
      reviewCount: 0,
      stock: 0,
      soldCount: 0,
      isAvailable: false,
      isVeg: false,
      isPopular: false,
      isRecommended: false,
      isFeatured: false,
      isBestSeller: false,
      isTrending: false,
      isFavorite: false,
      isNewArrival: false,
      isLimitedOffer: false,
      isOutOfStock: true,
      isTodaySpecial: false,
      isCampusExclusive: false,
      unit: '',
      brand: '',
      category: '',
      subCategory: '',
      shopName: '',
      preparationTime: '',
      calories: '',
      ingredients: '',
      allergens: '',
      tags: [],
      nutrition: {},
      metadata: {},
      createdAt: now,
      updatedAt: now,
    );
  }

  factory ProductModel.sample() {
    return ProductModel.empty().copyWith(
      id: 'sample_1',
      name: 'Sample Product',
      price: 99.0,
      category: foodCategory,
      isAvailable: true,
      isOutOfStock: false,
    );
  }

  factory ProductModel.food() {
    return ProductModel.empty().copyWith(
      category: foodCategory,
      isVeg: true,
      unit: 'Plate',
    );
  }

  factory ProductModel.juice() {
    return ProductModel.empty().copyWith(
      category: juiceCategory,
      unit: 'Glass',
    );
  }

  factory ProductModel.stationery() {
    return ProductModel.empty().copyWith(
      category: stationeryCategory,
      unit: 'Unit',
    );
  }

  factory ProductModel.gift() {
    return ProductModel.empty().copyWith(
      category: giftCategory,
      unit: 'Piece',
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  ProductModel copyWith({
    String? id,
    String? shopId,
    String? categoryId,
    String? name,
    String? shortName,
    String? description,
    String? shortDescription,
    String? image,
    List<String>? galleryImages,
    double? price,
    double? originalPrice,
    double? discountPrice,
    double? discountPercentage,
    double? rating,
    int? reviewCount,
    int? stock,
    int? soldCount,
    bool? isAvailable,
    bool? isVeg,
    bool? isPopular,
    bool? isRecommended,
    bool? isFeatured,
    bool? isBestSeller,
    bool? isTrending,
    bool? isFavorite,
    bool? isNewArrival,
    bool? isLimitedOffer,
    bool? isOutOfStock,
    bool? isTodaySpecial,
    bool? isCampusExclusive,
    String? unit,
    String? brand,
    String? category,
    String? subCategory,
    String? shopName,
    String? preparationTime,
    String? calories,
    String? ingredients,
    String? allergens,
    List<String>? tags,
    Map<String, dynamic>? nutrition,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      image: image ?? this.image,
      galleryImages: galleryImages ?? this.galleryImages,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPrice: discountPrice ?? this.discountPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      stock: stock ?? this.stock,
      soldCount: soldCount ?? this.soldCount,
      isAvailable: isAvailable ?? this.isAvailable,
      isVeg: isVeg ?? this.isVeg,
      isPopular: isPopular ?? this.isPopular,
      isRecommended: isRecommended ?? this.isRecommended,
      isFeatured: isFeatured ?? this.isFeatured,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      isTrending: isTrending ?? this.isTrending,
      isFavorite: isFavorite ?? this.isFavorite,
      isNewArrival: isNewArrival ?? this.isNewArrival,
      isLimitedOffer: isLimitedOffer ?? this.isLimitedOffer,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      isTodaySpecial: isTodaySpecial ?? this.isTodaySpecial,
      isCampusExclusive: isCampusExclusive ?? this.isCampusExclusive,
      unit: unit ?? this.unit,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      shopName: shopName ?? this.shopName,
      preparationTime: preparationTime ?? this.preparationTime,
      calories: calories ?? this.calories,
      ingredients: ingredients ?? this.ingredients,
      allergens: allergens ?? this.allergens,
      tags: tags ?? this.tags,
      nutrition: nutrition ?? this.nutrition,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shopId': shopId,
      'categoryId': categoryId,
      'name': name,
      'shortName': shortName,
      'description': description,
      'shortDescription': shortDescription,
      'image': image,
      'galleryImages': galleryImages,
      'price': price,
      'originalPrice': originalPrice,
      'discountPrice': discountPrice,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'reviewCount': reviewCount,
      'stock': stock,
      'soldCount': soldCount,
      'isAvailable': isAvailable,
      'isVeg': isVeg,
      'isPopular': isPopular,
      'isRecommended': isRecommended,
      'isFeatured': isFeatured,
      'isBestSeller': isBestSeller,
      'isTrending': isTrending,
      'isFavorite': isFavorite,
      'isNewArrival': isNewArrival,
      'isLimitedOffer': isLimitedOffer,
      'isOutOfStock': isOutOfStock,
      'isTodaySpecial': isTodaySpecial,
      'isCampusExclusive': isCampusExclusive,
      'unit': unit,
      'brand': brand,
      'category': category,
      'subCategory': subCategory,
      'shopName': shopName,
      'preparationTime': preparationTime,
      'calories': calories,
      'ingredients': ingredients,
      'allergens': allergens,
      'tags': tags,
      'nutrition': nutrition,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      shopId: map['shopId'] ?? '',
      categoryId: map['categoryId'] ?? '',
      name: map['name'] ?? '',
      shortName: map['shortName'] ?? '',
      description: map['description'] ?? '',
      shortDescription: map['shortDescription'] ?? '',
      image: map['image'] ?? '',
      galleryImages: List<String>.from(map['galleryImages'] ?? []),
      price: (map['price'] ?? 0.0).toDouble(),
      originalPrice: (map['originalPrice'] ?? 0.0).toDouble(),
      discountPrice: (map['discountPrice'] ?? 0.0).toDouble(),
      discountPercentage: (map['discountPercentage'] ?? 0.0).toDouble(),
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0) as int,
      stock: (map['stock'] ?? 0) as int,
      soldCount: (map['soldCount'] ?? 0) as int,
      isAvailable: map['isAvailable'] ?? false,
      isVeg: map['isVeg'] ?? false,
      isPopular: map['isPopular'] ?? false,
      isRecommended: map['isRecommended'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      isBestSeller: map['isBestSeller'] ?? false,
      isTrending: map['isTrending'] ?? false,
      isFavorite: map['isFavorite'] ?? false,
      isNewArrival: map['isNewArrival'] ?? false,
      isLimitedOffer: map['isLimitedOffer'] ?? false,
      isOutOfStock: map['isOutOfStock'] ?? true,
      isTodaySpecial: map['isTodaySpecial'] ?? false,
      isCampusExclusive: map['isCampusExclusive'] ?? false,
      unit: map['unit'] ?? '',
      brand: map['brand'] ?? '',
      category: map['category'] ?? '',
      subCategory: map['subCategory'] ?? '',
      shopName: map['shopName'] ?? '',
      preparationTime: map['preparationTime'] ?? '',
      calories: map['calories'] ?? '',
      ingredients: map['ingredients'] ?? '',
      allergens: map['allergens'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      nutrition: Map<String, dynamic>.from(map['nutrition'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductModel.fromJson(String source) => ProductModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static ProductModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return ProductModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get formattedPrice => '₹${price.toStringAsFixed(2)}';
  String get formattedDiscount => discountPercentage > 0 ? '${discountPercentage.toStringAsFixed(0)}% OFF' : '';
  String get formattedRating => rating.toStringAsFixed(1);
  String get formattedStock => stock > 0 ? '$stock in stock' : 'Out of stock';
  
  double get displayPrice => discountPrice > 0 ? discountPrice : price;
  String get displayName => shortName.isNotEmpty ? shortName : name;
  double get discountAmount => originalPrice > price ? originalPrice - price : 0.0;
  
  bool get hasDiscount => discountPercentage > 0 || originalPrice > price;
  bool get hasGallery => galleryImages.isNotEmpty;
  String get primaryImage => image.isNotEmpty ? image : (galleryImages.isNotEmpty ? galleryImages[0] : '');
  
  bool get isHealthy => calories.isNotEmpty && (int.tryParse(calories.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1000) < 300;
  bool get isLowStock => !isOutOfStock && stock < 10;
  bool get canPurchase => isAvailable && !isOutOfStock && stock > 0;
  bool get isPremium => price > 500;
  
  String get availabilityText => isAvailable ? (isOutOfStock ? 'Out of Stock' : 'Available') : 'Unavailable';
  String get stockStatus => isOutOfStock ? 'Sold Out' : (isLowStock ? 'Few Left' : 'In Stock');
  String get ratingText => '$rating ($reviewCount reviews)';
  String get reviewText => reviewCount == 0 ? 'No reviews yet' : '$reviewCount reviews';
  String get offerLabel => isLimitedOffer ? 'Limited Time' : (hasDiscount ? 'Special Offer' : '');

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidPrice => price >= 0;
  bool get hasValidName => name.isNotEmpty;
  bool get hasValidImage => image.isNotEmpty || galleryImages.isNotEmpty;
  bool get hasStock => stock > 0 && !isOutOfStock;
  bool get canAddToCart => canPurchase && hasValidPrice && hasValidName;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  ProductModel increaseStock(int amount) {
    final newStock = stock + amount;
    return copyWith(
      stock: newStock,
      isOutOfStock: newStock <= 0,
      updatedAt: DateTime.now(),
    );
  }

  ProductModel decreaseStock(int amount) {
    final newStock = stock - amount < 0 ? 0 : stock - amount;
    return copyWith(
      stock: newStock,
      isOutOfStock: newStock <= 0,
      updatedAt: DateTime.now(),
    );
  }

  ProductModel toggleFavorite() {
    return copyWith(isFavorite: !isFavorite, updatedAt: DateTime.now());
  }

  ProductModel markAsFeatured() {
    return copyWith(isFeatured: true, updatedAt: DateTime.now());
  }

  ProductModel markAsPopular() {
    return copyWith(isPopular: true, updatedAt: DateTime.now());
  }

  ProductModel markAsTrending() {
    return copyWith(isTrending: true, updatedAt: DateTime.now());
  }

  ProductModel markUnavailable() {
    return copyWith(isAvailable: false, updatedAt: DateTime.now());
  }

  ProductModel markAvailable() {
    return copyWith(isAvailable: true, updatedAt: DateTime.now());
  }

  ProductModel applyDiscount(double percentage) {
    final newDiscountPrice = price - (price * percentage / 100);
    return copyWith(
      originalPrice: price,
      discountPrice: newDiscountPrice,
      discountPercentage: percentage,
      updatedAt: DateTime.now(),
    );
  }

  ProductModel removeDiscount() {
    return copyWith(
      originalPrice: 0.0,
      discountPrice: 0.0,
      discountPercentage: 0.0,
      updatedAt: DateTime.now(),
    );
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Private helper logic is kept minimal for immutable models.
  // Most complex logic resides in Utility Methods or Getters.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, price: $price, stock: $stock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
