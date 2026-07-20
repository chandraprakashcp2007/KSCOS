import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class ReviewConstants {
  // Review Types
  static const String food = 'food';
  static const String juice = 'juice';
  static const String stationery = 'stationery';
  static const String gift = 'gift';

  // Sentiments
  static const String positive = 'positive';
  static const String neutral = 'neutral';
  static const String negative = 'negative';

  // Flags/Tags
  static const String featured = 'featured';
  static const String verified = 'verified';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a customer review in the KSCOS system.
class ReviewModel {
  // Fields
  final String id;
  final String reviewId;
  final String userId;
  final String studentId;
  final String orderId;
  final String productId;
  final String shopId;
  final String categoryId;
  final String productName;
  final String shopName;
  final String userName;
  final String userProfileImage;
  final String reviewTitle;
  final String reviewMessage;
  final String replyMessage;
  final String reviewType;
  final String sentiment;
  final String language;
  final double overallRating;
  final double foodQualityRating;
  final double tasteRating;
  final double serviceRating;
  final double deliveryRating;
  final double packagingRating;
  final double cleanlinessRating;
  final double valueForMoneyRating;
  final int helpfulVotes;
  final int reportCount;
  final List<String> reviewImages;
  final List<String> reviewVideos;
  final List<String> tags;
  final bool isVerifiedPurchase;
  final bool isEdited;
  final bool isPinned;
  final bool isFeatured;
  final bool isAnonymous;
  final bool isRecommended;
  final bool isReported;
  final bool isHidden;
  final bool hasReply;
  final bool isCampusReview;
  final Map<String, dynamic> metadata;
  final DateTime reviewedAt;
  final DateTime? repliedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants Accessors
  static const String typeFood = ReviewConstants.food;
  static const String typeJuice = ReviewConstants.juice;
  static const String typeStationery = ReviewConstants.stationery;
  static const String typeGift = ReviewConstants.gift;
  static const String sentimentPositive = ReviewConstants.positive;
  static const String sentimentNeutral = ReviewConstants.neutral;
  static const String sentimentNegative = ReviewConstants.negative;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const ReviewModel({
    required this.id,
    required this.reviewId,
    required this.userId,
    required this.studentId,
    required this.orderId,
    required this.productId,
    required this.shopId,
    required this.categoryId,
    required this.productName,
    required this.shopName,
    required this.userName,
    required this.userProfileImage,
    required this.reviewTitle,
    required this.reviewMessage,
    required this.replyMessage,
    required this.reviewType,
    required this.sentiment,
    required this.language,
    required this.overallRating,
    required this.foodQualityRating,
    required this.tasteRating,
    required this.serviceRating,
    required this.deliveryRating,
    required this.packagingRating,
    required this.cleanlinessRating,
    required this.valueForMoneyRating,
    required this.helpfulVotes,
    required this.reportCount,
    required this.reviewImages,
    required this.reviewVideos,
    required this.tags,
    required this.isVerifiedPurchase,
    required this.isEdited,
    required this.isPinned,
    required this.isFeatured,
    required this.isAnonymous,
    required this.isRecommended,
    required this.isReported,
    required this.isHidden,
    required this.hasReply,
    required this.isCampusReview,
    required this.metadata,
    required this.reviewedAt,
    this.repliedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.empty() {
    final now = DateTime.now();
    return ReviewModel(
      id: '',
      reviewId: '',
      userId: '',
      studentId: '',
      orderId: '',
      productId: '',
      shopId: '',
      categoryId: '',
      productName: '',
      shopName: '',
      userName: '',
      userProfileImage: '',
      reviewTitle: '',
      reviewMessage: '',
      replyMessage: '',
      reviewType: typeFood,
      sentiment: sentimentNeutral,
      language: 'en',
      overallRating: 0.0,
      foodQualityRating: 0.0,
      tasteRating: 0.0,
      serviceRating: 0.0,
      deliveryRating: 0.0,
      packagingRating: 0.0,
      cleanlinessRating: 0.0,
      valueForMoneyRating: 0.0,
      helpfulVotes: 0,
      reportCount: 0,
      reviewImages: [],
      reviewVideos: [],
      tags: [],
      isVerifiedPurchase: false,
      isEdited: false,
      isPinned: false,
      isFeatured: false,
      isAnonymous: false,
      isRecommended: true,
      isReported: false,
      isHidden: false,
      hasReply: false,
      isCampusReview: true,
      metadata: {},
      reviewedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory ReviewModel.sample() {
    final now = DateTime.now();
    return ReviewModel.empty().copyWith(
      id: 'rev_123',
      userName: 'Rahul Kumar',
      productName: 'Chicken Biryani',
      reviewTitle: 'Amazing Taste!',
      reviewMessage: 'The biryani was fresh and spicy. Highly recommended for students!',
      overallRating: 5.0,
      isVerifiedPurchase: true,
      reviewedAt: now,
    );
  }

  factory ReviewModel.foodReview({
    required String userId,
    required String productName,
    required double rating,
    String? message,
  }) {
    return ReviewModel.empty().copyWith(
      userId: userId,
      productName: productName,
      overallRating: rating,
      reviewMessage: message ?? '',
      reviewType: typeFood,
    );
  }

  factory ReviewModel.juiceReview({
    required String userId,
    required String productName,
    required double rating,
  }) {
    return ReviewModel.empty().copyWith(
      userId: userId,
      productName: productName,
      overallRating: rating,
      reviewType: typeJuice,
    );
  }

  factory ReviewModel.stationeryReview({
    required String userId,
    required String productName,
    required double rating,
  }) {
    return ReviewModel.empty().copyWith(
      userId: userId,
      productName: productName,
      overallRating: rating,
      reviewType: typeStationery,
    );
  }

  factory ReviewModel.giftReview({
    required String userId,
    required String productName,
    required double rating,
  }) {
    return ReviewModel.empty().copyWith(
      userId: userId,
      productName: productName,
      overallRating: rating,
      reviewType: typeGift,
    );
  }

  factory ReviewModel.featuredReview() {
    return ReviewModel.sample().copyWith(
      isFeatured: true,
      isPinned: true,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  ReviewModel copyWith({
    String? id,
    String? reviewId,
    String? userId,
    String? studentId,
    String? orderId,
    String? productId,
    String? shopId,
    String? categoryId,
    String? productName,
    String? shopName,
    String? userName,
    String? userProfileImage,
    String? reviewTitle,
    String? reviewMessage,
    String? replyMessage,
    String? reviewType,
    String? sentiment,
    String? language,
    double? overallRating,
    double? foodQualityRating,
    double? tasteRating,
    double? serviceRating,
    double? deliveryRating,
    double? packagingRating,
    double? cleanlinessRating,
    double? valueForMoneyRating,
    int? helpfulVotes,
    int? reportCount,
    List<String>? reviewImages,
    List<String>? reviewVideos,
    List<String>? tags,
    bool? isVerifiedPurchase,
    bool? isEdited,
    bool? isPinned,
    bool? isFeatured,
    bool? isAnonymous,
    bool? isRecommended,
    bool? isReported,
    bool? isHidden,
    bool? hasReply,
    bool? isCampusReview,
    Map<String, dynamic>? metadata,
    DateTime? reviewedAt,
    DateTime? repliedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      reviewId: reviewId ?? this.reviewId,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      shopId: shopId ?? this.shopId,
      categoryId: categoryId ?? this.categoryId,
      productName: productName ?? this.productName,
      shopName: shopName ?? this.shopName,
      userName: userName ?? this.userName,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      reviewTitle: reviewTitle ?? this.reviewTitle,
      reviewMessage: reviewMessage ?? this.reviewMessage,
      replyMessage: replyMessage ?? this.replyMessage,
      reviewType: reviewType ?? this.reviewType,
      sentiment: sentiment ?? this.sentiment,
      language: language ?? this.language,
      overallRating: overallRating ?? this.overallRating,
      foodQualityRating: foodQualityRating ?? this.foodQualityRating,
      tasteRating: tasteRating ?? this.tasteRating,
      serviceRating: serviceRating ?? this.serviceRating,
      deliveryRating: deliveryRating ?? this.deliveryRating,
      packagingRating: packagingRating ?? this.packagingRating,
      cleanlinessRating: cleanlinessRating ?? this.cleanlinessRating,
      valueForMoneyRating: valueForMoneyRating ?? this.valueForMoneyRating,
      helpfulVotes: helpfulVotes ?? this.helpfulVotes,
      reportCount: reportCount ?? this.reportCount,
      reviewImages: reviewImages ?? this.reviewImages,
      reviewVideos: reviewVideos ?? this.reviewVideos,
      tags: tags ?? this.tags,
      isVerifiedPurchase: isVerifiedPurchase ?? this.isVerifiedPurchase,
      isEdited: isEdited ?? this.isEdited,
      isPinned: isPinned ?? this.isPinned,
      isFeatured: isFeatured ?? this.isFeatured,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      isRecommended: isRecommended ?? this.isRecommended,
      isReported: isReported ?? this.isReported,
      isHidden: isHidden ?? this.isHidden,
      hasReply: hasReply ?? this.hasReply,
      isCampusReview: isCampusReview ?? this.isCampusReview,
      metadata: metadata ?? this.metadata,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      repliedAt: repliedAt ?? this.repliedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reviewId': reviewId,
      'userId': userId,
      'studentId': studentId,
      'orderId': orderId,
      'productId': productId,
      'shopId': shopId,
      'categoryId': categoryId,
      'productName': productName,
      'shopName': shopName,
      'userName': userName,
      'userProfileImage': userProfileImage,
      'reviewTitle': reviewTitle,
      'reviewMessage': reviewMessage,
      'replyMessage': replyMessage,
      'reviewType': reviewType,
      'sentiment': sentiment,
      'language': language,
      'overallRating': overallRating,
      'foodQualityRating': foodQualityRating,
      'tasteRating': tasteRating,
      'serviceRating': serviceRating,
      'deliveryRating': deliveryRating,
      'packagingRating': packagingRating,
      'cleanlinessRating': cleanlinessRating,
      'valueForMoneyRating': valueForMoneyRating,
      'helpfulVotes': helpfulVotes,
      'reportCount': reportCount,
      'reviewImages': reviewImages,
      'reviewVideos': reviewVideos,
      'tags': tags,
      'isVerifiedPurchase': isVerifiedPurchase,
      'isEdited': isEdited,
      'isPinned': isPinned,
      'isFeatured': isFeatured,
      'isAnonymous': isAnonymous,
      'isRecommended': isRecommended,
      'isReported': isReported,
      'isHidden': isHidden,
      'hasReply': hasReply,
      'isCampusReview': isCampusReview,
      'metadata': metadata,
      'reviewedAt': reviewedAt.toIso8601String(),
      'repliedAt': repliedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] ?? '',
      reviewId: map['reviewId'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      orderId: map['orderId'] ?? '',
      productId: map['productId'] ?? '',
      shopId: map['shopId'] ?? '',
      categoryId: map['categoryId'] ?? '',
      productName: map['productName'] ?? '',
      shopName: map['shopName'] ?? '',
      userName: map['userName'] ?? '',
      userProfileImage: map['userProfileImage'] ?? '',
      reviewTitle: map['reviewTitle'] ?? '',
      reviewMessage: map['reviewMessage'] ?? '',
      replyMessage: map['replyMessage'] ?? '',
      reviewType: map['reviewType'] ?? typeFood,
      sentiment: map['sentiment'] ?? sentimentNeutral,
      language: map['language'] ?? 'en',
      overallRating: (map['overallRating'] ?? 0.0).toDouble(),
      foodQualityRating: (map['foodQualityRating'] ?? 0.0).toDouble(),
      tasteRating: (map['tasteRating'] ?? 0.0).toDouble(),
      serviceRating: (map['serviceRating'] ?? 0.0).toDouble(),
      deliveryRating: (map['deliveryRating'] ?? 0.0).toDouble(),
      packagingRating: (map['packagingRating'] ?? 0.0).toDouble(),
      cleanlinessRating: (map['cleanlinessRating'] ?? 0.0).toDouble(),
      valueForMoneyRating: (map['valueForMoneyRating'] ?? 0.0).toDouble(),
      helpfulVotes: map['helpfulVotes'] ?? 0,
      reportCount: map['reportCount'] ?? 0,
      reviewImages: List<String>.from(map['reviewImages'] ?? []),
      reviewVideos: List<String>.from(map['reviewVideos'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      isVerifiedPurchase: map['isVerifiedPurchase'] ?? false,
      isEdited: map['isEdited'] ?? false,
      isPinned: map['isPinned'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      isAnonymous: map['isAnonymous'] ?? false,
      isRecommended: map['isRecommended'] ?? true,
      isReported: map['isReported'] ?? false,
      isHidden: map['isHidden'] ?? false,
      hasReply: map['hasReply'] ?? false,
      isCampusReview: map['isCampusReview'] ?? true,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      reviewedAt: map['reviewedAt'] != null ? DateTime.parse(map['reviewedAt']) : DateTime.now(),
      repliedAt: map['repliedAt'] != null ? DateTime.parse(map['repliedAt']) : null,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ReviewModel.fromJson(String source) => ReviewModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static ReviewModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return ReviewModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayUserName => isAnonymous ? 'Anonymous User' : (userName.isNotEmpty ? userName : 'Customer');
  String get displayTitle => reviewTitle.isNotEmpty ? reviewTitle : 'Review';
  String get displayMessage => reviewMessage.isNotEmpty ? reviewMessage : 'No comment provided.';
  String get displayReply => replyMessage.isNotEmpty ? replyMessage : 'No reply from owner yet.';

  String get formattedRating => overallRating.toStringAsFixed(1);
  String get formattedReviewDate {
    return '${reviewedAt.day}/${reviewedAt.month}/${reviewedAt.year}';
  }
  String get formattedHelpfulVotes => '$helpfulVotes helpful';
  String get formattedReportCount => '$reportCount reports';

  bool get hasImages => reviewImages.isNotEmpty;
  bool get hasVideos => reviewVideos.isNotEmpty;
  bool get hasMedia => hasImages || hasVideos;
  bool get hasReplyMessage => hasReply && replyMessage.isNotEmpty;

  bool get isPositive => sentiment == sentimentPositive || overallRating >= 4.0;
  bool get isNeutral => sentiment == sentimentNeutral || (overallRating > 2.0 && overallRating < 4.0);
  bool get isNegative => sentiment == sentimentNegative || overallRating <= 2.0;

  bool get canEdit => !isReported && !isHidden;
  bool get canDelete => true;
  bool get canReport => !isReported;
  bool get canLike => true;
  bool get canReply => !hasReply;

  bool get isFiveStar => overallRating == 5.0;
  bool get isVerifiedReview => isVerifiedPurchase;

  String get reviewSummary {
    if (reviewMessage.length > 50) {
      return '${reviewMessage.substring(0, 47)}...';
    }
    return reviewMessage;
  }

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidRating => overallRating >= 1.0 && overallRating <= 5.0;
  bool get hasValidMessage => reviewMessage.isNotEmpty && reviewMessage.length >= 5;
  bool get hasValidUser => userId.isNotEmpty;
  bool get hasValidProduct => productId.isNotEmpty;
  bool get hasValidShop => shopId.isNotEmpty;

  bool isEligibleReview() {
    return hasValidRating && hasValidUser && hasValidProduct && hasValidShop;
  }

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  ReviewModel addHelpfulVote() {
    return copyWith(
      helpfulVotes: helpfulVotes + 1,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel removeHelpfulVote() {
    return copyWith(
      helpfulVotes: helpfulVotes > 0 ? helpfulVotes - 1 : 0,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel reportReview() {
    return copyWith(
      isReported: true,
      reportCount: reportCount + 1,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel hideReview() {
    return copyWith(
      isHidden: true,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel showReview() {
    return copyWith(
      isHidden: false,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel pinReview() {
    return copyWith(
      isPinned: true,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel unpinReview() {
    return copyWith(
      isPinned: false,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel markFeatured() {
    return copyWith(
      isFeatured: true,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel removeFeatured() {
    return copyWith(
      isFeatured: false,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel addReply(String message) {
    final now = DateTime.now();
    return copyWith(
      replyMessage: message,
      hasReply: true,
      repliedAt: now,
      updatedAt: now,
    );
  }

  ReviewModel editReview({String? title, String? message, double? rating}) {
    return copyWith(
      reviewTitle: title ?? reviewTitle,
      reviewMessage: message ?? reviewMessage,
      overallRating: rating ?? overallRating,
      isEdited: true,
      updatedAt: DateTime.now(),
    );
  }

  ReviewModel updateRating(double newRating) {
    return copyWith(
      overallRating: newRating,
      updatedAt: DateTime.now(),
    );
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Internal logic is handled directly in utilities or getters for immutability.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'ReviewModel(id: $id, user: $userName, product: $productName, rating: $overallRating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReviewModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
