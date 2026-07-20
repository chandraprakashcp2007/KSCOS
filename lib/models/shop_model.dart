import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class ShopCategories {
  static const String foodCourt = 'food_court';
  static const String juiceShop = 'juice_shop';
  static const String stationery = 'stationery';
  static const String giftShop = 'gift_shop';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a shop in the KSCOS system.
class ShopModel {
  // Fields
  final String id;
  final String ownerId;
  final String name;
  final String shortName;
  final String description;
  final String shortDescription;
  final String logo;
  final String coverImage;
  final List<String> galleryImages;
  final String category;
  final String subCategory;
  final String location;
  final String building;
  final String floor;
  final String roomNumber;
  final String phone;
  final String email;
  final String openingTime;
  final String closingTime;
  final String estimatedPickupTime;
  final double rating;
  final int reviewCount;
  final int totalOrders;
  final bool isOpen;
  final bool isActive;
  final bool isFeatured;
  final bool isPopular;
  final bool isVerified;
  final bool supportsQrPickup;
  final bool supportsOnlinePayment;
  final bool supportsPreOrder;
  final bool supportsDelivery;
  final bool isCampusExclusive;
  final double minimumOrderAmount;
  final double deliveryFee;
  final double averageOrderValue;
  final Map<String, dynamic> operatingHours;
  final Map<String, dynamic> metadata;
  final List<String> tags;
  final List<String> acceptedPaymentMethods;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants accessors
  static const String foodCourtCategory = ShopCategories.foodCourt;
  static const String juiceShopCategory = ShopCategories.juiceShop;
  static const String stationeryCategory = ShopCategories.stationery;
  static const String giftShopCategory = ShopCategories.giftShop;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const ShopModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.shortName,
    required this.description,
    required this.shortDescription,
    required this.logo,
    required this.coverImage,
    required this.galleryImages,
    required this.category,
    required this.subCategory,
    required this.location,
    required this.building,
    required this.floor,
    required this.roomNumber,
    required this.phone,
    required this.email,
    required this.openingTime,
    required this.closingTime,
    required this.estimatedPickupTime,
    required this.rating,
    required this.reviewCount,
    required this.totalOrders,
    required this.isOpen,
    required this.isActive,
    required this.isFeatured,
    required this.isPopular,
    required this.isVerified,
    required this.supportsQrPickup,
    required this.supportsOnlinePayment,
    required this.supportsPreOrder,
    required this.supportsDelivery,
    required this.isCampusExclusive,
    required this.minimumOrderAmount,
    required this.deliveryFee,
    required this.averageOrderValue,
    required this.operatingHours,
    required this.metadata,
    required this.tags,
    required this.acceptedPaymentMethods,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShopModel.empty() {
    final now = DateTime.now();
    return ShopModel(
      id: '',
      ownerId: '',
      name: '',
      shortName: '',
      description: '',
      shortDescription: '',
      logo: '',
      coverImage: '',
      galleryImages: [],
      category: '',
      subCategory: '',
      location: '',
      building: '',
      floor: '',
      roomNumber: '',
      phone: '',
      email: '',
      openingTime: '09:00 AM',
      closingTime: '09:00 PM',
      estimatedPickupTime: '15-20 mins',
      rating: 0.0,
      reviewCount: 0,
      totalOrders: 0,
      isOpen: false,
      isActive: true,
      isFeatured: false,
      isPopular: false,
      isVerified: false,
      supportsQrPickup: true,
      supportsOnlinePayment: true,
      supportsPreOrder: true,
      supportsDelivery: false,
      isCampusExclusive: true,
      minimumOrderAmount: 0.0,
      deliveryFee: 0.0,
      averageOrderValue: 0.0,
      operatingHours: {},
      metadata: {},
      tags: [],
      acceptedPaymentMethods: ['CASH', 'UPI', 'WALLET'],
      createdAt: now,
      updatedAt: now,
    );
  }

  factory ShopModel.sample() {
    return ShopModel.empty().copyWith(
      id: 'shop_001',
      name: 'Campus Bites',
      shortName: 'Bites',
      category: foodCourtCategory,
      location: 'Main Food Court',
      rating: 4.5,
      reviewCount: 120,
      isOpen: true,
    );
  }

  factory ShopModel.foodCourt() {
    return ShopModel.empty().copyWith(
      category: foodCourtCategory,
      name: 'Main Food Court',
    );
  }

  factory ShopModel.juiceShop() {
    return ShopModel.empty().copyWith(
      category: juiceShopCategory,
      name: 'Fresh Juices',
    );
  }

  factory ShopModel.stationery() {
    return ShopModel.empty().copyWith(
      category: stationeryCategory,
      name: 'Campus Stationery',
    );
  }

  factory ShopModel.giftShop() {
    return ShopModel.empty().copyWith(
      category: giftShopCategory,
      name: 'Gift Corner',
    );
  }

  factory ShopModel.featured() {
    return ShopModel.empty().copyWith(
      isFeatured: true,
      name: 'Featured Shop',
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  ShopModel copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? shortName,
    String? description,
    String? shortDescription,
    String? logo,
    String? coverImage,
    List<String>? galleryImages,
    String? category,
    String? subCategory,
    String? location,
    String? building,
    String? floor,
    String? roomNumber,
    String? phone,
    String? email,
    String? openingTime,
    String? closingTime,
    String? estimatedPickupTime,
    double? rating,
    int? reviewCount,
    int? totalOrders,
    bool? isOpen,
    bool? isActive,
    bool? isFeatured,
    bool? isPopular,
    bool? isVerified,
    bool? supportsQrPickup,
    bool? supportsOnlinePayment,
    bool? supportsPreOrder,
    bool? supportsDelivery,
    bool? isCampusExclusive,
    double? minimumOrderAmount,
    double? deliveryFee,
    double? averageOrderValue,
    Map<String, dynamic>? operatingHours,
    Map<String, dynamic>? metadata,
    List<String>? tags,
    List<String>? acceptedPaymentMethods,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShopModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      logo: logo ?? this.logo,
      coverImage: coverImage ?? this.coverImage,
      galleryImages: galleryImages ?? this.galleryImages,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      location: location ?? this.location,
      building: building ?? this.building,
      floor: floor ?? this.floor,
      roomNumber: roomNumber ?? this.roomNumber,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      estimatedPickupTime: estimatedPickupTime ?? this.estimatedPickupTime,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      totalOrders: totalOrders ?? this.totalOrders,
      isOpen: isOpen ?? this.isOpen,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      isPopular: isPopular ?? this.isPopular,
      isVerified: isVerified ?? this.isVerified,
      supportsQrPickup: supportsQrPickup ?? this.supportsQrPickup,
      supportsOnlinePayment: supportsOnlinePayment ?? this.supportsOnlinePayment,
      supportsPreOrder: supportsPreOrder ?? this.supportsPreOrder,
      supportsDelivery: supportsDelivery ?? this.supportsDelivery,
      isCampusExclusive: isCampusExclusive ?? this.isCampusExclusive,
      minimumOrderAmount: minimumOrderAmount ?? this.minimumOrderAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      averageOrderValue: averageOrderValue ?? this.averageOrderValue,
      operatingHours: operatingHours ?? this.operatingHours,
      metadata: metadata ?? this.metadata,
      tags: tags ?? this.tags,
      acceptedPaymentMethods: acceptedPaymentMethods ?? this.acceptedPaymentMethods,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'shortName': shortName,
      'description': description,
      'shortDescription': shortDescription,
      'logo': logo,
      'coverImage': coverImage,
      'galleryImages': galleryImages,
      'category': category,
      'subCategory': subCategory,
      'location': location,
      'building': building,
      'floor': floor,
      'roomNumber': roomNumber,
      'phone': phone,
      'email': email,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'estimatedPickupTime': estimatedPickupTime,
      'rating': rating,
      'reviewCount': reviewCount,
      'totalOrders': totalOrders,
      'isOpen': isOpen,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'isPopular': isPopular,
      'isVerified': isVerified,
      'supportsQrPickup': supportsQrPickup,
      'supportsOnlinePayment': supportsOnlinePayment,
      'supportsPreOrder': supportsPreOrder,
      'supportsDelivery': supportsDelivery,
      'isCampusExclusive': isCampusExclusive,
      'minimumOrderAmount': minimumOrderAmount,
      'deliveryFee': deliveryFee,
      'averageOrderValue': averageOrderValue,
      'operatingHours': operatingHours,
      'metadata': metadata,
      'tags': tags,
      'acceptedPaymentMethods': acceptedPaymentMethods,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ShopModel.fromMap(Map<String, dynamic> map) {
    return ShopModel(
      id: map['id'] ?? '',
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      shortName: map['shortName'] ?? '',
      description: map['description'] ?? '',
      shortDescription: map['shortDescription'] ?? '',
      logo: map['logo'] ?? '',
      coverImage: map['coverImage'] ?? '',
      galleryImages: List<String>.from(map['galleryImages'] ?? []),
      category: map['category'] ?? '',
      subCategory: map['subCategory'] ?? '',
      location: map['location'] ?? '',
      building: map['building'] ?? '',
      floor: map['floor'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      openingTime: map['openingTime'] ?? '09:00 AM',
      closingTime: map['closingTime'] ?? '09:00 PM',
      estimatedPickupTime: map['estimatedPickupTime'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0) as int,
      totalOrders: (map['totalOrders'] ?? 0) as int,
      isOpen: map['isOpen'] ?? false,
      isActive: map['isActive'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      isPopular: map['isPopular'] ?? false,
      isVerified: map['isVerified'] ?? false,
      supportsQrPickup: map['supportsQrPickup'] ?? true,
      supportsOnlinePayment: map['supportsOnlinePayment'] ?? true,
      supportsPreOrder: map['supportsPreOrder'] ?? true,
      supportsDelivery: map['supportsDelivery'] ?? false,
      isCampusExclusive: map['isCampusExclusive'] ?? true,
      minimumOrderAmount: (map['minimumOrderAmount'] ?? 0.0).toDouble(),
      deliveryFee: (map['deliveryFee'] ?? 0.0).toDouble(),
      averageOrderValue: (map['averageOrderValue'] ?? 0.0).toDouble(),
      operatingHours: Map<String, dynamic>.from(map['operatingHours'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      tags: List<String>.from(map['tags'] ?? []),
      acceptedPaymentMethods: List<String>.from(map['acceptedPaymentMethods'] ?? []),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ShopModel.fromJson(String source) => ShopModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static ShopModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return ShopModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayName => shortName.isNotEmpty ? shortName : name;
  String get displayDescription => shortDescription.isNotEmpty ? shortDescription : description;
  String get primaryImage => logo.isNotEmpty ? logo : coverImage;
  
  bool get hasLogo => logo.isNotEmpty;
  bool get hasCoverImage => coverImage.isNotEmpty;
  bool get hasGallery => galleryImages.isNotEmpty;

  String get formattedRating => rating.toStringAsFixed(1);
  String get formattedReviewCount => '$reviewCount Reviews';
  String get formattedDeliveryFee => deliveryFee > 0 ? '₹${deliveryFee.toStringAsFixed(2)}' : 'Free';
  String get formattedMinimumOrder => '₹${minimumOrderAmount.toStringAsFixed(2)}';
  String get formattedAverageOrderValue => '₹${averageOrderValue.toStringAsFixed(2)}';
  
  String get formattedOperatingHours => '$openingTime - $closingTime';

  bool get isCurrentlyOpen => isOpen && isActive;
  bool get isClosed => !isCurrentlyOpen;
  
  String get statusText => isCurrentlyOpen ? 'Open Now' : 'Closed';
  String get categoryLabel => category.replaceAll('_', ' ').toUpperCase();

  bool get supportsCashlessPayment => acceptedPaymentMethods.any((e) => ['UPI', 'WALLET', 'CARD'].contains(e));
  bool get supportsWalletPayment => acceptedPaymentMethods.contains('WALLET');
  bool get supportsUpiPayment => acceptedPaymentMethods.contains('UPI');
  bool get supportsCardPayment => acceptedPaymentMethods.contains('CARD');

  bool get showFeaturedBadge => isFeatured;
  bool get showPopularBadge => isPopular;
  bool get showVerifiedBadge => isVerified;
  bool get showCampusExclusiveBadge => isCampusExclusive;

  bool get canPlaceOrder => isCurrentlyOpen && isActive;
  bool get canScheduleOrder => supportsPreOrder && isActive;

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidName => name.isNotEmpty && name.length >= 3;
  bool get hasValidLocation => location.isNotEmpty || (building.isNotEmpty && floor.isNotEmpty);
  bool get hasValidContact => phone.isNotEmpty || email.isNotEmpty;
  bool get hasValidHours => openingTime.isNotEmpty && closingTime.isNotEmpty;
  
  bool get canDisplay => isActive && hasValidName && (logo.isNotEmpty || coverImage.isNotEmpty);
  bool get canAcceptOrders => canPlaceOrder && hasValidContact;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  ShopModel openShop() => copyWith(isOpen: true, updatedAt: DateTime.now());
  ShopModel closeShop() => copyWith(isOpen: false, updatedAt: DateTime.now());
  ShopModel activate() => copyWith(isActive: true, updatedAt: DateTime.now());
  ShopModel deactivate() => copyWith(isActive: false, updatedAt: DateTime.now());
  
  ShopModel markFeatured(bool value) => copyWith(isFeatured: value, updatedAt: DateTime.now());
  ShopModel markPopular(bool value) => copyWith(isPopular: value, updatedAt: DateTime.now());
  
  ShopModel verify() => copyWith(isVerified: true, updatedAt: DateTime.now());
  ShopModel unverify() => copyWith(isVerified: false, updatedAt: DateTime.now());

  ShopModel updateRating(double newRating, int newReviewCount) {
    return copyWith(
      rating: newRating,
      reviewCount: newReviewCount,
      updatedAt: DateTime.now(),
    );
  }

  ShopModel incrementOrderCount() {
    return copyWith(
      totalOrders: totalOrders + 1,
      updatedAt: DateTime.now(),
    );
  }

  ShopModel toggleQrPickup() => copyWith(supportsQrPickup: !supportsQrPickup, updatedAt: DateTime.now());
  ShopModel toggleOnlinePayment() => copyWith(supportsOnlinePayment: !supportsOnlinePayment, updatedAt: DateTime.now());
  ShopModel togglePreOrder() => copyWith(supportsPreOrder: !supportsPreOrder, updatedAt: DateTime.now());
  ShopModel toggleDelivery() => copyWith(supportsDelivery: !supportsDelivery, updatedAt: DateTime.now());

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Private formatting logic if needed. 
  // Most logic is currently inline for efficiency.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'ShopModel(id: $id, name: $name, category: $category, isOpen: $isOpen)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShopModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
