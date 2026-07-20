class FoodModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String shopName;
  final String imageUrl;

  final double price;
  final double originalPrice;
  final double rating;

  final int totalReviews;
  final int preparationTime;

  final bool isAvailable;
  final bool isVeg;
  final bool isPopular;
  final bool isRecommended;
  final bool isBestSeller;

  final int stock;

  const FoodModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.shopName,
    required this.imageUrl,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.totalReviews,
    required this.preparationTime,
    required this.isAvailable,
    required this.isVeg,
    required this.isPopular,
    required this.isRecommended,
    required this.isBestSeller,
    required this.stock,
  });

  factory FoodModel.fromMap(Map<String, dynamic> map) {
    return FoodModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      shopName: map['shopName'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: (map['originalPrice'] ?? 0).toDouble(),
      rating: (map['rating'] ?? 0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      preparationTime: map['preparationTime'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      isVeg: map['isVeg'] ?? false,
      isPopular: map['isPopular'] ?? false,
      isRecommended: map['isRecommended'] ?? false,
      isBestSeller: map['isBestSeller'] ?? false,
      stock: map['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'shopName': shopName,
      'imageUrl': imageUrl,
      'price': price,
      'originalPrice': originalPrice,
      'rating': rating,
      'totalReviews': totalReviews,
      'preparationTime': preparationTime,
      'isAvailable': isAvailable,
      'isVeg': isVeg,
      'isPopular': isPopular,
      'isRecommended': isRecommended,
      'isBestSeller': isBestSeller,
      'stock': stock,
    };
  }

  FoodModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? shopName,
    String? imageUrl,
    double? price,
    double? originalPrice,
    double? rating,
    int? totalReviews,
    int? preparationTime,
    bool? isAvailable,
    bool? isVeg,
    bool? isPopular,
    bool? isRecommended,
    bool? isBestSeller,
    int? stock,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      shopName: shopName ?? this.shopName,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      preparationTime: preparationTime ?? this.preparationTime,
      isAvailable: isAvailable ?? this.isAvailable,
      isVeg: isVeg ?? this.isVeg,
      isPopular: isPopular ?? this.isPopular,
      isRecommended: isRecommended ?? this.isRecommended,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      stock: stock ?? this.stock,
    );
  }

  @override
  String toString() {
    return 'FoodModel(id: $id, name: $name, price: $price, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FoodModel &&
            runtimeType == other.runtimeType &&
            other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}