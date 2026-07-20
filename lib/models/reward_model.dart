import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class RewardConstants {
  // Reward Types
  static const String daily = 'daily';
  static const String weekly = 'weekly';
  static const String monthly = 'monthly';
  static const String achievement = 'achievement';
  static const String cashback = 'cashback';
  static const String festival = 'festival';
  static const String welcome = 'welcome';
  static const String milestone = 'milestone';

  // Reward Statuses
  static const String active = 'active';
  static const String redeemed = 'redeemed';
  static const String expired = 'expired';

  // Badge Levels
  static const String gold = 'gold';
  static const String silver = 'silver';
  static const String bronze = 'bronze';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a reward in the KSCOS system.
class RewardModel {
  // Fields
  final String id;
  final String rewardId;
  final String userId;
  final String studentId;
  final String rewardName;
  final String title;
  final String subtitle;
  final String description;
  final String rewardType;
  final String rewardCategory;
  final String rewardStatus;
  final String badgeName;
  final String badgeImage;
  final String icon;
  final String bannerImage;
  final String colorHex;
  final String campaignName;
  final String source;
  final String sourceId;
  final String couponId;
  final String orderId;
  final String transactionId;
  final String walletId;
  final int rewardPoints;
  final int earnedPoints;
  final int redeemedPoints;
  final int bonusPoints;
  final int availablePoints;
  final int lifetimePoints;
  final int requiredPoints;
  final int level;
  final int streakDays;
  final double rewardValue;
  final double cashbackAmount;
  final double redeemValue;
  final double multiplier;
  final bool isActive;
  final bool isRedeemed;
  final bool isExpired;
  final bool isFeatured;
  final bool isCampusReward;
  final bool isMilestoneReward;
  final bool isDailyReward;
  final bool isWeeklyReward;
  final bool isMonthlyReward;
  final bool isAchievementReward;
  final bool isTransferable;
  final bool notificationsEnabled;
  final List<String> tags;
  final List<String> eligibleCategories;
  final Map<String, dynamic> achievements;
  final Map<String, dynamic> metadata;
  final DateTime earnedAt;
  final DateTime? redeemedAt;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const RewardModel({
    required this.id,
    required this.rewardId,
    required this.userId,
    required this.studentId,
    required this.rewardName,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.rewardType,
    required this.rewardCategory,
    required this.rewardStatus,
    required this.badgeName,
    required this.badgeImage,
    required this.icon,
    required this.bannerImage,
    required this.colorHex,
    required this.campaignName,
    required this.source,
    required this.sourceId,
    required this.couponId,
    required this.orderId,
    required this.transactionId,
    required this.walletId,
    required this.rewardPoints,
    required this.earnedPoints,
    required this.redeemedPoints,
    required this.bonusPoints,
    required this.availablePoints,
    required this.lifetimePoints,
    required this.requiredPoints,
    required this.level,
    required this.streakDays,
    required this.rewardValue,
    required this.cashbackAmount,
    required this.redeemValue,
    required this.multiplier,
    required this.isActive,
    required this.isRedeemed,
    required this.isExpired,
    required this.isFeatured,
    required this.isCampusReward,
    required this.isMilestoneReward,
    required this.isDailyReward,
    required this.isWeeklyReward,
    required this.isMonthlyReward,
    required this.isAchievementReward,
    required this.isTransferable,
    required this.notificationsEnabled,
    required this.tags,
    required this.eligibleCategories,
    required this.achievements,
    required this.metadata,
    required this.earnedAt,
    this.redeemedAt,
    this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RewardModel.empty() {
    final now = DateTime.now();
    return RewardModel(
      id: '',
      rewardId: '',
      userId: '',
      studentId: '',
      rewardName: '',
      title: '',
      subtitle: '',
      description: '',
      rewardType: RewardConstants.daily,
      rewardCategory: '',
      rewardStatus: RewardConstants.active,
      badgeName: '',
      badgeImage: '',
      icon: '',
      bannerImage: '',
      colorHex: '#6200EE',
      campaignName: '',
      source: '',
      sourceId: '',
      couponId: '',
      orderId: '',
      transactionId: '',
      walletId: '',
      rewardPoints: 0,
      earnedPoints: 0,
      redeemedPoints: 0,
      bonusPoints: 0,
      availablePoints: 0,
      lifetimePoints: 0,
      requiredPoints: 0,
      level: 1,
      streakDays: 0,
      rewardValue: 0.0,
      cashbackAmount: 0.0,
      redeemValue: 0.0,
      multiplier: 1.0,
      isActive: true,
      isRedeemed: false,
      isExpired: false,
      isFeatured: false,
      isCampusReward: false,
      isMilestoneReward: false,
      isDailyReward: false,
      isWeeklyReward: false,
      isMonthlyReward: false,
      isAchievementReward: false,
      isTransferable: false,
      notificationsEnabled: true,
      tags: [],
      eligibleCategories: [],
      achievements: {},
      metadata: {},
      earnedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory RewardModel.sample() {
    return RewardModel.empty().copyWith(
      id: 'rew_123',
      rewardName: 'Coffee Master',
      title: 'Free Coffee Reward',
      rewardPoints: 100,
      isFeatured: true,
    );
  }

  factory RewardModel.dailyReward() {
    return RewardModel.empty().copyWith(
      rewardType: RewardConstants.daily,
      isDailyReward: true,
      rewardPoints: 10,
    );
  }

  factory RewardModel.weeklyReward() {
    return RewardModel.empty().copyWith(
      rewardType: RewardConstants.weekly,
      isWeeklyReward: true,
      rewardPoints: 50,
    );
  }

  factory RewardModel.monthlyReward() {
    return RewardModel.empty().copyWith(
      rewardType: RewardConstants.monthly,
      isMonthlyReward: true,
      rewardPoints: 200,
    );
  }

  factory RewardModel.achievementReward() {
    return RewardModel.empty().copyWith(
      rewardType: RewardConstants.achievement,
      isAchievementReward: true,
      badgeName: 'Expert',
    );
  }

  factory RewardModel.cashbackReward({required double amount}) {
    return RewardModel.empty().copyWith(
      rewardType: RewardConstants.cashback,
      cashbackAmount: amount,
    );
  }

  factory RewardModel.festivalReward() {
    return RewardModel.empty().copyWith(
      rewardType: RewardConstants.festival,
      isFeatured: true,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  RewardModel copyWith({
    String? id,
    String? rewardId,
    String? userId,
    String? studentId,
    String? rewardName,
    String? title,
    String? subtitle,
    String? description,
    String? rewardType,
    String? rewardCategory,
    String? rewardStatus,
    String? badgeName,
    String? badgeImage,
    String? icon,
    String? bannerImage,
    String? colorHex,
    String? campaignName,
    String? source,
    String? sourceId,
    String? couponId,
    String? orderId,
    String? transactionId,
    String? walletId,
    int? rewardPoints,
    int? earnedPoints,
    int? redeemedPoints,
    int? bonusPoints,
    int? availablePoints,
    int? lifetimePoints,
    int? requiredPoints,
    int? level,
    int? streakDays,
    double? rewardValue,
    double? cashbackAmount,
    double? redeemValue,
    double? multiplier,
    bool? isActive,
    bool? isRedeemed,
    bool? isExpired,
    bool? isFeatured,
    bool? isCampusReward,
    bool? isMilestoneReward,
    bool? isDailyReward,
    bool? isWeeklyReward,
    bool? isMonthlyReward,
    bool? isAchievementReward,
    bool? isTransferable,
    bool? notificationsEnabled,
    List<String>? tags,
    List<String>? eligibleCategories,
    Map<String, dynamic>? achievements,
    Map<String, dynamic>? metadata,
    DateTime? earnedAt,
    DateTime? redeemedAt,
    DateTime? expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RewardModel(
      id: id ?? this.id,
      rewardId: rewardId ?? this.rewardId,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      rewardName: rewardName ?? this.rewardName,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      rewardType: rewardType ?? this.rewardType,
      rewardCategory: rewardCategory ?? this.rewardCategory,
      rewardStatus: rewardStatus ?? this.rewardStatus,
      badgeName: badgeName ?? this.badgeName,
      badgeImage: badgeImage ?? this.badgeImage,
      icon: icon ?? this.icon,
      bannerImage: bannerImage ?? this.bannerImage,
      colorHex: colorHex ?? this.colorHex,
      campaignName: campaignName ?? this.campaignName,
      source: source ?? this.source,
      sourceId: sourceId ?? this.sourceId,
      couponId: couponId ?? this.couponId,
      orderId: orderId ?? this.orderId,
      transactionId: transactionId ?? this.transactionId,
      walletId: walletId ?? this.walletId,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      earnedPoints: earnedPoints ?? this.earnedPoints,
      redeemedPoints: redeemedPoints ?? this.redeemedPoints,
      bonusPoints: bonusPoints ?? this.bonusPoints,
      availablePoints: availablePoints ?? this.availablePoints,
      lifetimePoints: lifetimePoints ?? this.lifetimePoints,
      requiredPoints: requiredPoints ?? this.requiredPoints,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      rewardValue: rewardValue ?? this.rewardValue,
      cashbackAmount: cashbackAmount ?? this.cashbackAmount,
      redeemValue: redeemValue ?? this.redeemValue,
      multiplier: multiplier ?? this.multiplier,
      isActive: isActive ?? this.isActive,
      isRedeemed: isRedeemed ?? this.isRedeemed,
      isExpired: isExpired ?? this.isExpired,
      isFeatured: isFeatured ?? this.isFeatured,
      isCampusReward: isCampusReward ?? this.isCampusReward,
      isMilestoneReward: isMilestoneReward ?? this.isMilestoneReward,
      isDailyReward: isDailyReward ?? this.isDailyReward,
      isWeeklyReward: isWeeklyReward ?? this.isWeeklyReward,
      isMonthlyReward: isMonthlyReward ?? this.isMonthlyReward,
      isAchievementReward: isAchievementReward ?? this.isAchievementReward,
      isTransferable: isTransferable ?? this.isTransferable,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      tags: tags ?? this.tags,
      eligibleCategories: eligibleCategories ?? this.eligibleCategories,
      achievements: achievements ?? this.achievements,
      metadata: metadata ?? this.metadata,
      earnedAt: earnedAt ?? this.earnedAt,
      redeemedAt: redeemedAt ?? this.redeemedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rewardId': rewardId,
      'userId': userId,
      'studentId': studentId,
      'rewardName': rewardName,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'rewardType': rewardType,
      'rewardCategory': rewardCategory,
      'rewardStatus': rewardStatus,
      'badgeName': badgeName,
      'badgeImage': badgeImage,
      'icon': icon,
      'bannerImage': bannerImage,
      'colorHex': colorHex,
      'campaignName': campaignName,
      'source': source,
      'sourceId': sourceId,
      'couponId': couponId,
      'orderId': orderId,
      'transactionId': transactionId,
      'walletId': walletId,
      'rewardPoints': rewardPoints,
      'earnedPoints': earnedPoints,
      'redeemedPoints': redeemedPoints,
      'bonusPoints': bonusPoints,
      'availablePoints': availablePoints,
      'lifetimePoints': lifetimePoints,
      'requiredPoints': requiredPoints,
      'level': level,
      'streakDays': streakDays,
      'rewardValue': rewardValue,
      'cashbackAmount': cashbackAmount,
      'redeemValue': redeemValue,
      'multiplier': multiplier,
      'isActive': isActive,
      'isRedeemed': isRedeemed,
      'isExpired': isExpired,
      'isFeatured': isFeatured,
      'isCampusReward': isCampusReward,
      'isMilestoneReward': isMilestoneReward,
      'isDailyReward': isDailyReward,
      'isWeeklyReward': isWeeklyReward,
      'isMonthlyReward': isMonthlyReward,
      'isAchievementReward': isAchievementReward,
      'isTransferable': isTransferable,
      'notificationsEnabled': notificationsEnabled,
      'tags': tags,
      'eligibleCategories': eligibleCategories,
      'achievements': achievements,
      'metadata': metadata,
      'earnedAt': earnedAt.toIso8601String(),
      'redeemedAt': redeemedAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RewardModel.fromMap(Map<String, dynamic> map) {
    return RewardModel(
      id: map['id'] ?? '',
      rewardId: map['rewardId'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      rewardName: map['rewardName'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      description: map['description'] ?? '',
      rewardType: map['rewardType'] ?? RewardConstants.daily,
      rewardCategory: map['rewardCategory'] ?? '',
      rewardStatus: map['rewardStatus'] ?? RewardConstants.active,
      badgeName: map['badgeName'] ?? '',
      badgeImage: map['badgeImage'] ?? '',
      icon: map['icon'] ?? '',
      bannerImage: map['bannerImage'] ?? '',
      colorHex: map['colorHex'] ?? '#6200EE',
      campaignName: map['campaignName'] ?? '',
      source: map['source'] ?? '',
      sourceId: map['sourceId'] ?? '',
      couponId: map['couponId'] ?? '',
      orderId: map['orderId'] ?? '',
      transactionId: map['transactionId'] ?? '',
      walletId: map['walletId'] ?? '',
      rewardPoints: map['rewardPoints'] ?? 0,
      earnedPoints: map['earnedPoints'] ?? 0,
      redeemedPoints: map['redeemedPoints'] ?? 0,
      bonusPoints: map['bonusPoints'] ?? 0,
      availablePoints: map['availablePoints'] ?? 0,
      lifetimePoints: map['lifetimePoints'] ?? 0,
      requiredPoints: map['requiredPoints'] ?? 0,
      level: map['level'] ?? 1,
      streakDays: map['streakDays'] ?? 0,
      rewardValue: (map['rewardValue'] ?? 0.0).toDouble(),
      cashbackAmount: (map['cashbackAmount'] ?? 0.0).toDouble(),
      redeemValue: (map['redeemValue'] ?? 0.0).toDouble(),
      multiplier: (map['multiplier'] ?? 1.0).toDouble(),
      isActive: map['isActive'] ?? false,
      isRedeemed: map['isRedeemed'] ?? false,
      isExpired: map['isExpired'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      isCampusReward: map['isCampusReward'] ?? false,
      isMilestoneReward: map['isMilestoneReward'] ?? false,
      isDailyReward: map['isDailyReward'] ?? false,
      isWeeklyReward: map['isWeeklyReward'] ?? false,
      isMonthlyReward: map['isMonthlyReward'] ?? false,
      isAchievementReward: map['isAchievementReward'] ?? false,
      isTransferable: map['isTransferable'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      tags: List<String>.from(map['tags'] ?? []),
      eligibleCategories: List<String>.from(map['eligibleCategories'] ?? []),
      achievements: Map<String, dynamic>.from(map['achievements'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      earnedAt: map['earnedAt'] != null ? DateTime.parse(map['earnedAt']) : DateTime.now(),
      redeemedAt: map['redeemedAt'] != null ? DateTime.parse(map['redeemedAt']) : null,
      expiresAt: map['expiresAt'] != null ? DateTime.parse(map['expiresAt']) : null,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory RewardModel.fromJson(String source) => RewardModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static RewardModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return RewardModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayTitle => title.isNotEmpty ? title : rewardName;
  String get displaySubtitle => subtitle.isNotEmpty ? subtitle : description;
  String get displayDescription => description;

  String get formattedRewardPoints => rewardPoints.toString();
  String get formattedAvailablePoints => availablePoints.toString();
  String get formattedRedeemedPoints => redeemedPoints.toString();
  String get formattedLifetimePoints => lifetimePoints.toString();

  String get formattedRewardValue => '₹${rewardValue.toStringAsFixed(2)}';
  String get formattedCashback => '₹${cashbackAmount.toStringAsFixed(2)}';
  String get formattedRedeemValue => '₹${redeemValue.toStringAsFixed(2)}';

  String get formattedExpiry {
    if (expiresAt == null) return 'Never';
    return '${expiresAt!.day}/${expiresAt!.month}/${expiresAt!.year}';
  }

  String get displayLevel => 'Level $level';
  String get displayBadge => badgeName.isNotEmpty ? badgeName : 'None';
  String get displayStatus => rewardStatus.toUpperCase();

  double get rewardProgress {
    if (requiredPoints <= 0) return 1.0;
    return (earnedPoints / requiredPoints).clamp(0.0, 1.0);
  }

  double get rewardPercentage => rewardProgress * 100;

  int get remainingPoints => (requiredPoints - earnedPoints).clamp(0, requiredPoints);

  bool get isClaimable => !isRedeemed && !isExpired && isActive && earnedPoints >= requiredPoints;
  bool get canRedeem => !isRedeemed && !isExpired && isActive;
  bool get canTransfer => isTransferable && !isRedeemed && !isExpired && isActive;

  bool get hasExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  bool get hasBadge => badgeName.isNotEmpty;
  bool get hasBanner => bannerImage.isNotEmpty;
  bool get hasBonus => bonusPoints > 0;

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidReward => id.isNotEmpty && rewardName.isNotEmpty;
  bool get hasValidPoints => rewardPoints >= 0 && earnedPoints >= 0;
  bool get hasValidLevel => level >= 1;
  bool get hasValidValue => rewardValue >= 0;

  bool isEligible(int userPoints, {int userLevel = 1}) {
    if (!isActive || isExpired || isRedeemed) return false;
    if (requiredPoints > 0 && userPoints < requiredPoints) return false;
    if (level > userLevel) return false;
    return true;
  }

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  RewardModel earnPoints(int points) {
    if (points <= 0) return this;
    final now = DateTime.now();
    return copyWith(
      earnedPoints: earnedPoints + points,
      availablePoints: availablePoints + points,
      lifetimePoints: lifetimePoints + points,
      updatedAt: now,
    );
  }

  RewardModel redeemPoints(int points) {
    if (points <= 0 || points > availablePoints) return this;
    final now = DateTime.now();
    return copyWith(
      availablePoints: availablePoints - points,
      redeemedPoints: redeemedPoints + points,
      isRedeemed: availablePoints - points == 0,
      redeemedAt: now,
      updatedAt: now,
    );
  }

  RewardModel addBonus(int points) {
    if (points <= 0) return this;
    return copyWith(
      bonusPoints: bonusPoints + points,
      rewardPoints: rewardPoints + points,
      updatedAt: DateTime.now(),
    );
  }

  RewardModel removeBonus(int points) {
    if (points <= 0) return this;
    return copyWith(
      bonusPoints: (bonusPoints - points).clamp(0, bonusPoints),
      rewardPoints: (rewardPoints - points).clamp(0, rewardPoints),
      updatedAt: DateTime.now(),
    );
  }

  RewardModel increaseLevel() {
    return copyWith(
      level: level + 1,
      updatedAt: DateTime.now(),
    );
  }

  RewardModel decreaseLevel() {
    return copyWith(
      level: (level - 1).clamp(1, level),
      updatedAt: DateTime.now(),
    );
  }

  RewardModel claimReward() {
    final now = DateTime.now();
    return copyWith(
      isRedeemed: true,
      rewardStatus: RewardConstants.redeemed,
      redeemedAt: now,
      updatedAt: now,
    );
  }

  RewardModel expireReward() {
    return copyWith(
      isExpired: true,
      rewardStatus: RewardConstants.expired,
      updatedAt: DateTime.now(),
    );
  }

  RewardModel renewReward(DateTime newExpiry) {
    return copyWith(
      expiresAt: newExpiry,
      isExpired: false,
      rewardStatus: RewardConstants.active,
      updatedAt: DateTime.now(),
    );
  }

  double calculateRewardValue() {
    return rewardPoints * multiplier;
  }

  double calculateCashback() {
    return cashbackAmount;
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
    return 'RewardModel(id: $id, name: $rewardName, points: $rewardPoints, status: $rewardStatus)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RewardModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
