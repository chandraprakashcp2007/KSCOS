import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class CategoryConstants {
  static const String food = 'food';
  static const String juice = 'juice';
  static const String stationery = 'stationery';
  static const String gift = 'gift';
  static const String featured = 'featured';
  static const String popular = 'popular';
  static const String recommended = 'recommended';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a category in the KSCOS system.
class CategoryModel {
  // Fields
  final String id;
  final String name;
  final String shortName;
  final String description;
  final String image;
  final String icon;
  final String bannerImage;
  final String themeColor;
  final String gradientStartColor;
  final String gradientEndColor;
  final String categoryType;
  final String parentCategory;
  final int displayOrder;
  final int totalProducts;
  final int totalShops;
  final double averageRating;
  final bool isActive;
  final bool isPopular;
  final bool isFeatured;
  final bool isTrending;
  final bool isCampusService;
  final bool isFoodCategory;
  final bool isVisible;
  final bool isRecommended;
  final bool allowSearch;
  final bool allowFiltering;
  final Map<String, dynamic> metadata;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants accessors
  static const String categoryFood = CategoryConstants.food;
  static const String categoryJuice = CategoryConstants.juice;
  static const String categoryStationery = CategoryConstants.stationery;
  static const String categoryGift = CategoryConstants.gift;
  static const String categoryFeatured = CategoryConstants.featured;
  static const String categoryPopular = CategoryConstants.popular;
  static const String categoryRecommended = CategoryConstants.recommended;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const CategoryModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.description,
    required this.image,
    required this.icon,
    required this.bannerImage,
    required this.themeColor,
    required this.gradientStartColor,
    required this.gradientEndColor,
    required this.categoryType,
    required this.parentCategory,
    required this.displayOrder,
    required this.totalProducts,
    required this.totalShops,
    required this.averageRating,
    required this.isActive,
    required this.isPopular,
    required this.isFeatured,
    required this.isTrending,
    required this.isCampusService,
    required this.isFoodCategory,
    required this.isVisible,
    required this.isRecommended,
    required this.allowSearch,
    required this.allowFiltering,
    required this.metadata,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryModel.empty() {
    final now = DateTime.now();
    return CategoryModel(
      id: '',
      name: '',
      shortName: '',
      description: '',
      image: '',
      icon: '',
      bannerImage: '',
      themeColor: '#FFFFFF',
      gradientStartColor: '#FFFFFF',
      gradientEndColor: '#FFFFFF',
      categoryType: '',
      parentCategory: '',
      displayOrder: 0,
      totalProducts: 0,
      totalShops: 0,
      averageRating: 0.0,
      isActive: true,
      isPopular: false,
      isFeatured: false,
      isTrending: false,
      isCampusService: false,
      isFoodCategory: false,
      isVisible: true,
      isRecommended: false,
      allowSearch: true,
      allowFiltering: true,
      metadata: {},
      tags: [],
      createdAt: now,
      updatedAt: now,
    );
  }

  factory CategoryModel.food() {
    return CategoryModel.empty().copyWith(
      categoryType: categoryFood,
      isFoodCategory: true,
      name: 'Food & Dining',
    );
  }

  factory CategoryModel.juice() {
    return CategoryModel.empty().copyWith(
      categoryType: categoryJuice,
      name: 'Juices & Beverages',
    );
  }

  factory CategoryModel.stationery() {
    return CategoryModel.empty().copyWith(
      categoryType: categoryStationery,
      name: 'Stationery & Books',
    );
  }

  factory CategoryModel.gift() {
    return CategoryModel.empty().copyWith(
      categoryType: categoryGift,
      name: 'Gifts & Novelties',
    );
  }

  factory CategoryModel.featured() {
    return CategoryModel.empty().copyWith(
      isFeatured: true,
      name: 'Featured Categories',
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  CategoryModel copyWith({
    String? id,
    String? name,
    String? shortName,
    String? description,
    String? image,
    String? icon,
    String? bannerImage,
    String? themeColor,
    String? gradientStartColor,
    String? gradientEndColor,
    String? categoryType,
    String? parentCategory,
    int? displayOrder,
    int? totalProducts,
    int? totalShops,
    double? averageRating,
    bool? isActive,
    bool? isPopular,
    bool? isFeatured,
    bool? isTrending,
    bool? isCampusService,
    bool? isFoodCategory,
    bool? isVisible,
    bool? isRecommended,
    bool? allowSearch,
    bool? allowFiltering,
    Map<String, dynamic>? metadata,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      description: description ?? this.description,
      image: image ?? this.image,
      icon: icon ?? this.icon,
      bannerImage: bannerImage ?? this.bannerImage,
      themeColor: themeColor ?? this.themeColor,
      gradientStartColor: gradientStartColor ?? this.gradientStartColor,
      gradientEndColor: gradientEndColor ?? this.gradientEndColor,
      categoryType: categoryType ?? this.categoryType,
      parentCategory: parentCategory ?? this.parentCategory,
      displayOrder: displayOrder ?? this.displayOrder,
      totalProducts: totalProducts ?? this.totalProducts,
      totalShops: totalShops ?? this.totalShops,
      averageRating: averageRating ?? this.averageRating,
      isActive: isActive ?? this.isActive,
      isPopular: isPopular ?? this.isPopular,
      isFeatured: isFeatured ?? this.isFeatured,
      isTrending: isTrending ?? this.isTrending,
      isCampusService: isCampusService ?? this.isCampusService,
      isFoodCategory: isFoodCategory ?? this.isFoodCategory,
      isVisible: isVisible ?? this.isVisible,
      isRecommended: isRecommended ?? this.isRecommended,
      allowSearch: allowSearch ?? this.allowSearch,
      allowFiltering: allowFiltering ?? this.allowFiltering,
      metadata: metadata ?? this.metadata,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'description': description,
      'image': image,
      'icon': icon,
      'bannerImage': bannerImage,
      'themeColor': themeColor,
      'gradientStartColor': gradientStartColor,
      'gradientEndColor': gradientEndColor,
      'categoryType': categoryType,
      'parentCategory': parentCategory,
      'displayOrder': displayOrder,
      'totalProducts': totalProducts,
      'totalShops': totalShops,
      'averageRating': averageRating,
      'isActive': isActive,
      'isPopular': isPopular,
      'isFeatured': isFeatured,
      'isTrending': isTrending,
      'isCampusService': isCampusService,
      'isFoodCategory': isFoodCategory,
      'isVisible': isVisible,
      'isRecommended': isRecommended,
      'allowSearch': allowSearch,
      'allowFiltering': allowFiltering,
      'metadata': metadata,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      shortName: map['shortName'] ?? '',
      description: map['description'] ?? '',
      image: map['image'] ?? '',
      icon: map['icon'] ?? '',
      bannerImage: map['bannerImage'] ?? '',
      themeColor: map['themeColor'] ?? '#FFFFFF',
      gradientStartColor: map['gradientStartColor'] ?? '#FFFFFF',
      gradientEndColor: map['gradientEndColor'] ?? '#FFFFFF',
      categoryType: map['categoryType'] ?? '',
      parentCategory: map['parentCategory'] ?? '',
      displayOrder: (map['displayOrder'] ?? 0) as int,
      totalProducts: (map['totalProducts'] ?? 0) as int,
      totalShops: (map['totalShops'] ?? 0) as int,
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      isPopular: map['isPopular'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      isTrending: map['isTrending'] ?? false,
      isCampusService: map['isCampusService'] ?? false,
      isFoodCategory: map['isFoodCategory'] ?? false,
      isVisible: map['isVisible'] ?? true,
      isRecommended: map['isRecommended'] ?? false,
      allowSearch: map['allowSearch'] ?? true,
      allowFiltering: map['allowFiltering'] ?? true,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory CategoryModel.fromJson(String source) =>
      CategoryModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static CategoryModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return CategoryModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayTitle => shortName.isNotEmpty ? shortName : name;
  String get displayDescription => description.isNotEmpty ? description : 'No description available';
  String get primaryImage => image.isNotEmpty ? image : bannerImage;
  List<String> get gradientColors => [gradientStartColor, gradientEndColor];
  
  bool get hasBanner => bannerImage.isNotEmpty;
  bool get hasIcon => icon.isNotEmpty;
  bool get hasImage => image.isNotEmpty;

  String get formattedProductCount => '$totalProducts Products';
  String get formattedShopCount => '$totalShops Shops';
  String get formattedRating => averageRating.toStringAsFixed(1);

  bool get isFood => categoryType == categoryFood || isFoodCategory;
  bool get isJuice => categoryType == categoryJuice;
  bool get isStationery => categoryType == categoryStationery;
  bool get isGift => categoryType == categoryGift;

  bool get isRootCategory => parentCategory.isEmpty;
  bool get isChildCategory => parentCategory.isNotEmpty;
  bool get isAvailable => isActive && isVisible;
  bool get showOnHome => isVisible && (isPopular || isFeatured || isTrending);

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidName => name.isNotEmpty && name.length >= 2;
  bool get hasValidImage => image.isNotEmpty || bannerImage.isNotEmpty || icon.isNotEmpty;
  bool get hasProducts => totalProducts > 0;
  bool get hasShops => totalShops > 0;
  bool get canDisplay => isVisible && hasValidName && hasValidImage;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  CategoryModel incrementProductCount() {
    return copyWith(totalProducts: totalProducts + 1, updatedAt: DateTime.now());
  }

  CategoryModel decrementProductCount() {
    return copyWith(
      totalProducts: totalProducts > 0 ? totalProducts - 1 : 0,
      updatedAt: DateTime.now(),
    );
  }

  CategoryModel incrementShopCount() {
    return copyWith(totalShops: totalShops + 1, updatedAt: DateTime.now());
  }

  CategoryModel decrementShopCount() {
    return copyWith(
      totalShops: totalShops > 0 ? totalShops - 1 : 0,
      updatedAt: DateTime.now(),
    );
  }

  CategoryModel markFeatured(bool value) {
    return copyWith(isFeatured: value, updatedAt: DateTime.now());
  }

  CategoryModel markPopular(bool value) {
    return copyWith(isPopular: value, updatedAt: DateTime.now());
  }

  CategoryModel markTrending(bool value) {
    return copyWith(isTrending: value, updatedAt: DateTime.now());
  }

  CategoryModel enableSearch(bool value) {
    return copyWith(allowSearch: value, updatedAt: DateTime.now());
  }

  CategoryModel disableSearch() => enableSearch(false);

  CategoryModel enableFiltering(bool value) {
    return copyWith(allowFiltering: value, updatedAt: DateTime.now());
  }

  CategoryModel disableFiltering() => enableFiltering(false);

  CategoryModel activate() {
    return copyWith(isActive: true, updatedAt: DateTime.now());
  }

  CategoryModel deactivate() {
    return copyWith(isActive: false, updatedAt: DateTime.now());
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Simple formatting helper
  // (In a more complex model, this would hold logic for theme processing etc.)

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, type: $categoryType)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategoryModel && 
           other.id == id && 
           other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
