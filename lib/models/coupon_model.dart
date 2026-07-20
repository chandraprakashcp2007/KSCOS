import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class CouponConstants {
  // Coupon Types
  static const String percentage = 'percentage';
  static const String flatAmount = 'flat_amount';
  static const String cashback = 'cashback';
  static const String reward = 'reward';

  // Categories / Campaigns
  static const String welcome = 'welcome';
  static const String festival = 'festival';
  static const String food = 'food';
  static const String juice = 'juice';
  static const String stationery = 'stationery';
  static const String gift = 'gift';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a discount coupon in the KSCOS system.
class CouponModel {
  // Fields
  final String id;
  final String couponId;
  final String couponCode;
  final String title;
  final String shortTitle;
  final String description;
  final String shortDescription;
  final String termsAndConditions;
  final String category;
  final String couponType;
  final String campaignName;
  final String createdBy;
  final String shopId;
  final String shopName;
  final String image;
  final String bannerImage;
  final String themeColor;
  final String currency;
  final double discountValue;
  final double discountPercentage;
  final double maximumDiscount;
  final double minimumOrderAmount;
  final double maximumOrderAmount;
  final double cashbackAmount;
  final double rewardPoints;
  final int totalCoupons;
  final int redeemedCoupons;
  final int remainingCoupons;
  final int usageLimit;
  final int usagePerUser;
  final bool isActive;
  final bool isFeatured;
  final bool isCampusWide;
  final bool isExclusive;
  final bool isStackable;
  final bool isAutoApply;
  final bool isFirstOrderOnly;
  final bool isStudentOnly;
  final bool isShopSpecific;
  final bool isExpired;
  final bool isRedeemed;
  final bool allowWalletPayment;
  final bool allowRewardPoints;
  final List<String> applicableCategories;
  final List<String> applicableProducts;
  final List<String> applicableShops;
  final List<String> excludedProducts;
  final List<String> excludedCategories;
  final Map<String, dynamic> eligibilityRules;
  final Map<String, dynamic> metadata;
  final DateTime validFrom;
  final DateTime validUntil;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants Accessors
  static const String typePercentage = CouponConstants.percentage;
  static const String typeFlatAmount = CouponConstants.flatAmount;
  static const String typeCashback = CouponConstants.cashback;
  static const String typeReward = CouponConstants.reward;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const CouponModel({
    required this.id,
    required this.couponId,
    required this.couponCode,
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.shortDescription,
    required this.termsAndConditions,
    required this.category,
    required this.couponType,
    required this.campaignName,
    required this.createdBy,
    required this.shopId,
    required this.shopName,
    required this.image,
    required this.bannerImage,
    required this.themeColor,
    required this.currency,
    required this.discountValue,
    required this.discountPercentage,
    required this.maximumDiscount,
    required this.minimumOrderAmount,
    required this.maximumOrderAmount,
    required this.cashbackAmount,
    required this.rewardPoints,
    required this.totalCoupons,
    required this.redeemedCoupons,
    required this.remainingCoupons,
    required this.usageLimit,
    required this.usagePerUser,
    required this.isActive,
    required this.isFeatured,
    required this.isCampusWide,
    required this.isExclusive,
    required this.isStackable,
    required this.isAutoApply,
    required this.isFirstOrderOnly,
    required this.isStudentOnly,
    required this.isShopSpecific,
    required this.isExpired,
    required this.isRedeemed,
    required this.allowWalletPayment,
    required this.allowRewardPoints,
    required this.applicableCategories,
    required this.applicableProducts,
    required this.applicableShops,
    required this.excludedProducts,
    required this.excludedCategories,
    required this.eligibilityRules,
    required this.metadata,
    required this.validFrom,
    required this.validUntil,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CouponModel.empty() {
    final now = DateTime.now();
    return CouponModel(
      id: '',
      couponId: '',
      couponCode: '',
      title: '',
      shortTitle: '',
      description: '',
      shortDescription: '',
      termsAndConditions: '',
      category: '',
      couponType: typePercentage,
      campaignName: '',
      createdBy: '',
      shopId: '',
      shopName: '',
      image: '',
      bannerImage: '',
      themeColor: '0xFF6200EE',
      currency: 'INR',
      discountValue: 0.0,
      discountPercentage: 0.0,
      maximumDiscount: 0.0,
      minimumOrderAmount: 0.0,
      maximumOrderAmount: 0.0,
      cashbackAmount: 0.0,
      rewardPoints: 0.0,
      totalCoupons: 0,
      redeemedCoupons: 0,
      remainingCoupons: 0,
      usageLimit: 1,
      usagePerUser: 1,
      isActive: false,
      isFeatured: false,
      isCampusWide: true,
      isExclusive: false,
      isStackable: false,
      isAutoApply: false,
      isFirstOrderOnly: false,
      isStudentOnly: false,
      isShopSpecific: false,
      isExpired: false,
      isRedeemed: false,
      allowWalletPayment: true,
      allowRewardPoints: true,
      applicableCategories: [],
      applicableProducts: [],
      applicableShops: [],
      excludedProducts: [],
      excludedCategories: [],
      eligibilityRules: {},
      metadata: {},
      validFrom: now,
      validUntil: now.add(const Duration(days: 30)),
      createdAt: now,
      updatedAt: now,
    );
  }

  factory CouponModel.sample() {
    return CouponModel.empty().copyWith(
      id: 'cp_123',
      couponCode: 'KSCOS50',
      title: 'Get 50% Off on Your First Order',
      shortTitle: '50% OFF',
      discountPercentage: 50.0,
      maximumDiscount: 100.0,
      minimumOrderAmount: 150.0,
      isActive: true,
    );
  }

  factory CouponModel.welcomeCoupon() {
    return CouponModel.empty().copyWith(
      couponCode: 'WELCOME',
      title: 'Welcome Discount',
      shortTitle: 'WELCOME',
      category: CouponConstants.welcome,
      discountValue: 50.0,
      couponType: typeFlatAmount,
      isFirstOrderOnly: true,
      isActive: true,
    );
  }

  factory CouponModel.festivalCoupon() {
    return CouponModel.empty().copyWith(
      couponCode: 'FESTIVAL20',
      title: 'Festival Celebration Offer',
      shortTitle: '20% OFF',
      category: CouponConstants.festival,
      discountPercentage: 20.0,
      isActive: true,
    );
  }

  factory CouponModel.foodCoupon() {
    return CouponModel.empty().copyWith(
      couponCode: 'FOODIE',
      title: 'Delicious Food Discount',
      category: CouponConstants.food,
      applicableCategories: ['food', 'meals'],
      discountPercentage: 10.0,
      isActive: true,
    );
  }

  factory CouponModel.juiceCoupon() {
    return CouponModel.empty().copyWith(
      couponCode: 'REFRESH',
      title: 'Juice Bar Special',
      category: CouponConstants.juice,
      applicableCategories: ['beverages', 'juice'],
      discountValue: 15.0,
      couponType: typeFlatAmount,
      isActive: true,
    );
  }

  factory CouponModel.stationeryCoupon() {
    return CouponModel.empty().copyWith(
      couponCode: 'STUDY',
      title: 'Stationery Discount',
      category: CouponConstants.stationery,
      applicableCategories: ['stationery', 'books'],
      discountPercentage: 5.0,
      isActive: true,
    );
  }

  factory CouponModel.giftCoupon() {
    return CouponModel.empty().copyWith(
      couponCode: 'GIFT50',
      title: 'Gift Voucher',
      category: CouponConstants.gift,
      discountValue: 50.0,
      couponType: typeFlatAmount,
      isActive: true,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  CouponModel copyWith({
    String? id,
    String? couponId,
    String? couponCode,
    String? title,
    String? shortTitle,
    String? description,
    String? shortDescription,
    String? termsAndConditions,
    String? category,
    String? couponType,
    String? campaignName,
    String? createdBy,
    String? shopId,
    String? shopName,
    String? image,
    String? bannerImage,
    String? themeColor,
    String? currency,
    double? discountValue,
    double? discountPercentage,
    double? maximumDiscount,
    double? minimumOrderAmount,
    double? maximumOrderAmount,
    double? cashbackAmount,
    double? rewardPoints,
    int? totalCoupons,
    int? redeemedCoupons,
    int? remainingCoupons,
    int? usageLimit,
    int? usagePerUser,
    bool? isActive,
    bool? isFeatured,
    bool? isCampusWide,
    bool? isExclusive,
    bool? isStackable,
    bool? isAutoApply,
    bool? isFirstOrderOnly,
    bool? isStudentOnly,
    bool? isShopSpecific,
    bool? isExpired,
    bool? isRedeemed,
    bool? allowWalletPayment,
    bool? allowRewardPoints,
    List<String>? applicableCategories,
    List<String>? applicableProducts,
    List<String>? applicableShops,
    List<String>? excludedProducts,
    List<String>? excludedCategories,
    Map<String, dynamic>? eligibilityRules,
    Map<String, dynamic>? metadata,
    DateTime? validFrom,
    DateTime? validUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CouponModel(
      id: id ?? this.id,
      couponId: couponId ?? this.couponId,
      couponCode: couponCode ?? this.couponCode,
      title: title ?? this.title,
      shortTitle: shortTitle ?? this.shortTitle,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      category: category ?? this.category,
      couponType: couponType ?? this.couponType,
      campaignName: campaignName ?? this.campaignName,
      createdBy: createdBy ?? this.createdBy,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      image: image ?? this.image,
      bannerImage: bannerImage ?? this.bannerImage,
      themeColor: themeColor ?? this.themeColor,
      currency: currency ?? this.currency,
      discountValue: discountValue ?? this.discountValue,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      maximumDiscount: maximumDiscount ?? this.maximumDiscount,
      minimumOrderAmount: minimumOrderAmount ?? this.minimumOrderAmount,
      maximumOrderAmount: maximumOrderAmount ?? this.maximumOrderAmount,
      cashbackAmount: cashbackAmount ?? this.cashbackAmount,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      totalCoupons: totalCoupons ?? this.totalCoupons,
      redeemedCoupons: redeemedCoupons ?? this.redeemedCoupons,
      remainingCoupons: remainingCoupons ?? this.remainingCoupons,
      usageLimit: usageLimit ?? this.usageLimit,
      usagePerUser: usagePerUser ?? this.usagePerUser,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      isCampusWide: isCampusWide ?? this.isCampusWide,
      isExclusive: isExclusive ?? this.isExclusive,
      isStackable: isStackable ?? this.isStackable,
      isAutoApply: isAutoApply ?? this.isAutoApply,
      isFirstOrderOnly: isFirstOrderOnly ?? this.isFirstOrderOnly,
      isStudentOnly: isStudentOnly ?? this.isStudentOnly,
      isShopSpecific: isShopSpecific ?? this.isShopSpecific,
      isExpired: isExpired ?? this.isExpired,
      isRedeemed: isRedeemed ?? this.isRedeemed,
      allowWalletPayment: allowWalletPayment ?? this.allowWalletPayment,
      allowRewardPoints: allowRewardPoints ?? this.allowRewardPoints,
      applicableCategories: applicableCategories ?? this.applicableCategories,
      applicableProducts: applicableProducts ?? this.applicableProducts,
      applicableShops: applicableShops ?? this.applicableShops,
      excludedProducts: excludedProducts ?? this.excludedProducts,
      excludedCategories: excludedCategories ?? this.excludedCategories,
      eligibilityRules: eligibilityRules ?? this.eligibilityRules,
      metadata: metadata ?? this.metadata,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'couponId': couponId,
      'couponCode': couponCode,
      'title': title,
      'shortTitle': shortTitle,
      'description': description,
      'shortDescription': shortDescription,
      'termsAndConditions': termsAndConditions,
      'category': category,
      'couponType': couponType,
      'campaignName': campaignName,
      'createdBy': createdBy,
      'shopId': shopId,
      'shopName': shopName,
      'image': image,
      'bannerImage': bannerImage,
      'themeColor': themeColor,
      'currency': currency,
      'discountValue': discountValue,
      'discountPercentage': discountPercentage,
      'maximumDiscount': maximumDiscount,
      'minimumOrderAmount': minimumOrderAmount,
      'maximumOrderAmount': maximumOrderAmount,
      'cashbackAmount': cashbackAmount,
      'rewardPoints': rewardPoints,
      'totalCoupons': totalCoupons,
      'redeemedCoupons': redeemedCoupons,
      'remainingCoupons': remainingCoupons,
      'usageLimit': usageLimit,
      'usagePerUser': usagePerUser,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'isCampusWide': isCampusWide,
      'isExclusive': isExclusive,
      'isStackable': isStackable,
      'isAutoApply': isAutoApply,
      'isFirstOrderOnly': isFirstOrderOnly,
      'isStudentOnly': isStudentOnly,
      'isShopSpecific': isShopSpecific,
      'isExpired': isExpired,
      'isRedeemed': isRedeemed,
      'allowWalletPayment': allowWalletPayment,
      'allowRewardPoints': allowRewardPoints,
      'applicableCategories': applicableCategories,
      'applicableProducts': applicableProducts,
      'applicableShops': applicableShops,
      'excludedProducts': excludedProducts,
      'excludedCategories': excludedCategories,
      'eligibilityRules': eligibilityRules,
      'metadata': metadata,
      'validFrom': validFrom.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      id: map['id'] ?? '',
      couponId: map['couponId'] ?? '',
      couponCode: map['couponCode'] ?? '',
      title: map['title'] ?? '',
      shortTitle: map['shortTitle'] ?? '',
      description: map['description'] ?? '',
      shortDescription: map['shortDescription'] ?? '',
      termsAndConditions: map['termsAndConditions'] ?? '',
      category: map['category'] ?? '',
      couponType: map['couponType'] ?? typePercentage,
      campaignName: map['campaignName'] ?? '',
      createdBy: map['createdBy'] ?? '',
      shopId: map['shopId'] ?? '',
      shopName: map['shopName'] ?? '',
      image: map['image'] ?? '',
      bannerImage: map['bannerImage'] ?? '',
      themeColor: map['themeColor'] ?? '0xFF6200EE',
      currency: map['currency'] ?? 'INR',
      discountValue: (map['discountValue'] ?? 0.0).toDouble(),
      discountPercentage: (map['discountPercentage'] ?? 0.0).toDouble(),
      maximumDiscount: (map['maximumDiscount'] ?? 0.0).toDouble(),
      minimumOrderAmount: (map['minimumOrderAmount'] ?? 0.0).toDouble(),
      maximumOrderAmount: (map['maximumOrderAmount'] ?? 0.0).toDouble(),
      cashbackAmount: (map['cashbackAmount'] ?? 0.0).toDouble(),
      rewardPoints: (map['rewardPoints'] ?? 0.0).toDouble(),
      totalCoupons: map['totalCoupons'] ?? 0,
      redeemedCoupons: map['redeemedCoupons'] ?? 0,
      remainingCoupons: map['remainingCoupons'] ?? 0,
      usageLimit: map['usageLimit'] ?? 1,
      usagePerUser: map['usagePerUser'] ?? 1,
      isActive: map['isActive'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      isCampusWide: map['isCampusWide'] ?? true,
      isExclusive: map['isExclusive'] ?? false,
      isStackable: map['isStackable'] ?? false,
      isAutoApply: map['isAutoApply'] ?? false,
      isFirstOrderOnly: map['isFirstOrderOnly'] ?? false,
      isStudentOnly: map['isStudentOnly'] ?? false,
      isShopSpecific: map['isShopSpecific'] ?? false,
      isExpired: map['isExpired'] ?? false,
      isRedeemed: map['isRedeemed'] ?? false,
      allowWalletPayment: map['allowWalletPayment'] ?? true,
      allowRewardPoints: map['allowRewardPoints'] ?? true,
      applicableCategories: List<String>.from(map['applicableCategories'] ?? []),
      applicableProducts: List<String>.from(map['applicableProducts'] ?? []),
      applicableShops: List<String>.from(map['applicableShops'] ?? []),
      excludedProducts: List<String>.from(map['excludedProducts'] ?? []),
      excludedCategories: List<String>.from(map['excludedCategories'] ?? []),
      eligibilityRules: Map<String, dynamic>.from(map['eligibilityRules'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      validFrom: map['validFrom'] != null ? DateTime.parse(map['validFrom']) : DateTime.now(),
      validUntil: map['validUntil'] != null ? DateTime.parse(map['validUntil']) : DateTime.now(),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory CouponModel.fromJson(String source) => CouponModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static CouponModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return CouponModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get _currencySymbol => currency == 'INR' ? '₹' : (currency == 'USD' ? '\$' : currency);

  String get displayTitle => title.isNotEmpty ? title : 'Special Offer';
  String get displayDescription => description.isNotEmpty ? description : 'Enjoy savings on your order.';
  String get displayCode => couponCode.toUpperCase();

  String get formattedDiscount {
    if (couponType == typePercentage) return '${discountPercentage.toStringAsFixed(0)}%';
    return '$_currencySymbol${discountValue.toStringAsFixed(0)}';
  }

  String get formattedMaximumDiscount => '$_currencySymbol${maximumDiscount.toStringAsFixed(0)}';
  String get formattedMinimumOrder => '$_currencySymbol${minimumOrderAmount.toStringAsFixed(0)}';
  String get formattedRewardPoints => rewardPoints.toStringAsFixed(0);
  String get formattedCashback => '$_currencySymbol${cashbackAmount.toStringAsFixed(0)}';

  String get formattedValidity {
    return '${validFrom.day}/${validFrom.month}/${validFrom.year} - ${validUntil.day}/${validUntil.month}/${validUntil.year}';
  }

  String get formattedUsage => '$redeemedCoupons / ${totalCoupons > 0 ? totalCoupons : '∞'}';

  String get discountLabel => couponType == typePercentage ? '$formattedDiscount OFF' : 'Flat $formattedDiscount OFF';
  String get offerLabel => 'Get $formattedDiscount OFF';
  
  String get validityText {
    final now = DateTime.now();
    if (now.isBefore(validFrom)) return 'Starts soon';
    if (now.isAfter(validUntil)) return 'Expired';
    final daysLeft = validUntil.difference(now).inDays;
    if (daysLeft == 0) return 'Expires today';
    return 'Expires in $daysLeft days';
  }

  String get remainingCouponsText => totalCoupons > 0 ? '${totalCoupons - redeemedCoupons} left' : 'Unlimited';
  String get usageText => usageLimit > 0 ? 'Limit $usageLimit per user' : 'No limit';

  bool get isCurrentlyValid {
    final now = DateTime.now();
    return isActive && !isExpired && now.isAfter(validFrom) && now.isBefore(validUntil);
  }

  bool get isAvailable => isCurrentlyValid && (totalCoupons == 0 || redeemedCoupons < totalCoupons);

  bool get canRedeem => isAvailable && !isRedeemed;
  
  bool get canApply => isActive && !isExpired;

  bool get hasImage => image.isNotEmpty;
  bool get hasBanner => bannerImage.isNotEmpty;
  bool get isUnlimited => totalCoupons == 0;

  double get remainingPercentage {
    if (totalCoupons == 0) return 100.0;
    return ((totalCoupons - redeemedCoupons) / totalCoupons) * 100;
  }

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidCode => couponCode.isNotEmpty && couponCode.length >= 3;
  bool get hasValidDiscount => discountValue > 0 || discountPercentage > 0 || cashbackAmount > 0 || rewardPoints > 0;
  bool get hasValidDate => validUntil.isAfter(validFrom);
  bool get hasValidShop => !isShopSpecific || shopId.isNotEmpty;
  bool get hasValidCategory => category.isNotEmpty || applicableCategories.isNotEmpty;

  bool isEligible(double orderAmount, {String? userId, String? userShopId, bool isFirstOrder = false}) {
    if (!isActive || isExpired) return false;
    if (orderAmount < minimumOrderAmount) return false;
    if (maximumOrderAmount > 0 && orderAmount > maximumOrderAmount) return false;
    if (isFirstOrderOnly && !isFirstOrder) return false;
    if (isShopSpecific && userShopId != shopId) return false;
    return true;
  }

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  CouponModel activate() {
    return copyWith(isActive: true, updatedAt: DateTime.now());
  }

  CouponModel deactivate() {
    return copyWith(isActive: false, updatedAt: DateTime.now());
  }

  CouponModel expire() {
    return copyWith(isExpired: true, updatedAt: DateTime.now());
  }

  CouponModel renew(DateTime newExpiry) {
    return copyWith(
      validUntil: newExpiry,
      isExpired: false,
      isActive: true,
      updatedAt: DateTime.now(),
    );
  }

  CouponModel redeem() {
    return copyWith(
      redeemedCoupons: redeemedCoupons + 1,
      isRedeemed: true,
      updatedAt: DateTime.now(),
    );
  }

  CouponModel restore() {
    return copyWith(
      redeemedCoupons: redeemedCoupons > 0 ? redeemedCoupons - 1 : 0,
      isRedeemed: false,
      updatedAt: DateTime.now(),
    );
  }

  CouponModel increaseUsage() {
    return copyWith(redeemedCoupons: redeemedCoupons + 1, updatedAt: DateTime.now());
  }

  CouponModel decreaseUsage() {
    return copyWith(
      redeemedCoupons: redeemedCoupons > 0 ? redeemedCoupons - 1 : 0,
      updatedAt: DateTime.now(),
    );
  }

  double applyDiscount(double orderAmount) {
    if (!isEligible(orderAmount)) return orderAmount;
    final discount = calculateDiscount(orderAmount);
    return orderAmount - discount;
  }

  double calculateDiscount(double orderAmount) {
    double discount = 0.0;
    if (couponType == typePercentage) {
      discount = orderAmount * (discountPercentage / 100);
      if (maximumDiscount > 0 && discount > maximumDiscount) {
        discount = maximumDiscount;
      }
    } else if (couponType == typeFlatAmount) {
      discount = discountValue;
    }
    return discount > orderAmount ? orderAmount : discount;
  }

  double calculateCashback(double orderAmount) {
    if (couponType != typeCashback) return 0.0;
    return cashbackAmount;
  }

  double calculateRewardPoints(double orderAmount) {
    if (couponType != typeReward) return 0.0;
    return rewardPoints;
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Internal calculations are minimal and handled within utility methods or getters.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'CouponModel(id: $id, code: $couponCode, type: $couponType, discount: $formattedDiscount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CouponModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
