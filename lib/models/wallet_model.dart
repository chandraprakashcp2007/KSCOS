import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class WalletConstants {
  // Wallet Types
  static const String campusWallet = 'campus_wallet';
  static const String studentWallet = 'student_wallet';
  static const String premiumWallet = 'premium_wallet';

  // Wallet Statuses
  static const String active = 'active';
  static const String inactive = 'inactive';
  static const String frozen = 'frozen';

  // Defaults
  static const String defaultCurrency = 'INR';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a user's wallet in the KSCOS system.
class WalletModel {
  // Fields
  final String id;
  final String walletId;
  final String userId;
  final String studentId;
  final String walletNumber;
  final String walletName;
  final String walletType;
  final String walletStatus;
  final String currency;
  final double availableBalance;
  final double blockedBalance;
  final double pendingBalance;
  final double totalBalance;
  final double totalEarned;
  final double totalSpent;
  final double totalRefunded;
  final double totalCashback;
  final double totalRewardsValue;
  final int rewardPoints;
  final int lifetimeRewardPoints;
  final int redeemedRewardPoints;
  final int pendingRewardPoints;
  final bool isActive;
  final bool isVerified;
  final bool isFrozen;
  final bool isCampusWallet;
  final bool allowRecharge;
  final bool allowTransfer;
  final bool allowWithdraw;
  final bool autoRedeemRewards;
  final bool notificationsEnabled;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> metadata;
  final List<String> linkedPaymentMethods;
  final DateTime lastTransactionAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const WalletModel({
    required this.id,
    required this.walletId,
    required this.userId,
    required this.studentId,
    required this.walletNumber,
    required this.walletName,
    required this.walletType,
    required this.walletStatus,
    required this.currency,
    required this.availableBalance,
    required this.blockedBalance,
    required this.pendingBalance,
    required this.totalBalance,
    required this.totalEarned,
    required this.totalSpent,
    required this.totalRefunded,
    required this.totalCashback,
    required this.totalRewardsValue,
    required this.rewardPoints,
    required this.lifetimeRewardPoints,
    required this.redeemedRewardPoints,
    required this.pendingRewardPoints,
    required this.isActive,
    required this.isVerified,
    required this.isFrozen,
    required this.isCampusWallet,
    required this.allowRecharge,
    required this.allowTransfer,
    required this.allowWithdraw,
    required this.autoRedeemRewards,
    required this.notificationsEnabled,
    required this.settings,
    required this.metadata,
    required this.linkedPaymentMethods,
    required this.lastTransactionAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WalletModel.empty() {
    final now = DateTime.now();
    return WalletModel(
      id: '',
      walletId: '',
      userId: '',
      studentId: '',
      walletNumber: '',
      walletName: 'My Wallet',
      walletType: WalletConstants.studentWallet,
      walletStatus: WalletConstants.inactive,
      currency: WalletConstants.defaultCurrency,
      availableBalance: 0.0,
      blockedBalance: 0.0,
      pendingBalance: 0.0,
      totalBalance: 0.0,
      totalEarned: 0.0,
      totalSpent: 0.0,
      totalRefunded: 0.0,
      totalCashback: 0.0,
      totalRewardsValue: 0.0,
      rewardPoints: 0,
      lifetimeRewardPoints: 0,
      redeemedRewardPoints: 0,
      pendingRewardPoints: 0,
      isActive: false,
      isVerified: false,
      isFrozen: false,
      isCampusWallet: false,
      allowRecharge: true,
      allowTransfer: false,
      allowWithdraw: false,
      autoRedeemRewards: false,
      notificationsEnabled: true,
      settings: {},
      metadata: {},
      linkedPaymentMethods: [],
      lastTransactionAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory WalletModel.sample() {
    return WalletModel.empty().copyWith(
      id: 'w_123',
      walletId: 'WAL-8829-102',
      userId: 'user_456',
      studentId: 'STU9928',
      walletNumber: '1234 5678 9012',
      walletName: 'Rahul\'s Wallet',
      walletStatus: WalletConstants.active,
      availableBalance: 1250.50,
      totalBalance: 1250.50,
      rewardPoints: 450,
      isActive: true,
      isVerified: true,
      isCampusWallet: true,
    );
  }

  factory WalletModel.studentWallet({
    required String userId,
    required String studentId,
    required String name,
  }) {
    return WalletModel.empty().copyWith(
      userId: userId,
      studentId: studentId,
      walletName: name,
      walletType: WalletConstants.studentWallet,
      isCampusWallet: true,
      allowRecharge: true,
      allowTransfer: true,
      isActive: true,
    );
  }

  factory WalletModel.premiumWallet({
    required String userId,
    required String name,
  }) {
    return WalletModel.empty().copyWith(
      userId: userId,
      walletName: name,
      walletType: WalletConstants.premiumWallet,
      isCampusWallet: false,
      allowRecharge: true,
      allowTransfer: true,
      allowWithdraw: true,
      isActive: true,
      isVerified: true,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  WalletModel copyWith({
    String? id,
    String? walletId,
    String? userId,
    String? studentId,
    String? walletNumber,
    String? walletName,
    String? walletType,
    String? walletStatus,
    String? currency,
    double? availableBalance,
    double? blockedBalance,
    double? pendingBalance,
    double? totalBalance,
    double? totalEarned,
    double? totalSpent,
    double? totalRefunded,
    double? totalCashback,
    double? totalRewardsValue,
    int? rewardPoints,
    int? lifetimeRewardPoints,
    int? redeemedRewardPoints,
    int? pendingRewardPoints,
    bool? isActive,
    bool? isVerified,
    bool? isFrozen,
    bool? isCampusWallet,
    bool? allowRecharge,
    bool? allowTransfer,
    bool? allowWithdraw,
    bool? autoRedeemRewards,
    bool? notificationsEnabled,
    Map<String, dynamic>? settings,
    Map<String, dynamic>? metadata,
    List<String>? linkedPaymentMethods,
    DateTime? lastTransactionAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WalletModel(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      walletNumber: walletNumber ?? this.walletNumber,
      walletName: walletName ?? this.walletName,
      walletType: walletType ?? this.walletType,
      walletStatus: walletStatus ?? this.walletStatus,
      currency: currency ?? this.currency,
      availableBalance: availableBalance ?? this.availableBalance,
      blockedBalance: blockedBalance ?? this.blockedBalance,
      pendingBalance: pendingBalance ?? this.pendingBalance,
      totalBalance: totalBalance ?? this.totalBalance,
      totalEarned: totalEarned ?? this.totalEarned,
      totalSpent: totalSpent ?? this.totalSpent,
      totalRefunded: totalRefunded ?? this.totalRefunded,
      totalCashback: totalCashback ?? this.totalCashback,
      totalRewardsValue: totalRewardsValue ?? this.totalRewardsValue,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      lifetimeRewardPoints: lifetimeRewardPoints ?? this.lifetimeRewardPoints,
      redeemedRewardPoints: redeemedRewardPoints ?? this.redeemedRewardPoints,
      pendingRewardPoints: pendingRewardPoints ?? this.pendingRewardPoints,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      isFrozen: isFrozen ?? this.isFrozen,
      isCampusWallet: isCampusWallet ?? this.isCampusWallet,
      allowRecharge: allowRecharge ?? this.allowRecharge,
      allowTransfer: allowTransfer ?? this.allowTransfer,
      allowWithdraw: allowWithdraw ?? this.allowWithdraw,
      autoRedeemRewards: autoRedeemRewards ?? this.autoRedeemRewards,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      settings: settings ?? this.settings,
      metadata: metadata ?? this.metadata,
      linkedPaymentMethods: linkedPaymentMethods ?? this.linkedPaymentMethods,
      lastTransactionAt: lastTransactionAt ?? this.lastTransactionAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'walletId': walletId,
      'userId': userId,
      'studentId': studentId,
      'walletNumber': walletNumber,
      'walletName': walletName,
      'walletType': walletType,
      'walletStatus': walletStatus,
      'currency': currency,
      'availableBalance': availableBalance,
      'blockedBalance': blockedBalance,
      'pendingBalance': pendingBalance,
      'totalBalance': totalBalance,
      'totalEarned': totalEarned,
      'totalSpent': totalSpent,
      'totalRefunded': totalRefunded,
      'totalCashback': totalCashback,
      'totalRewardsValue': totalRewardsValue,
      'rewardPoints': rewardPoints,
      'lifetimeRewardPoints': lifetimeRewardPoints,
      'redeemedRewardPoints': redeemedRewardPoints,
      'pendingRewardPoints': pendingRewardPoints,
      'isActive': isActive,
      'isVerified': isVerified,
      'isFrozen': isFrozen,
      'isCampusWallet': isCampusWallet,
      'allowRecharge': allowRecharge,
      'allowTransfer': allowTransfer,
      'allowWithdraw': allowWithdraw,
      'autoRedeemRewards': autoRedeemRewards,
      'notificationsEnabled': notificationsEnabled,
      'settings': settings,
      'metadata': metadata,
      'linkedPaymentMethods': linkedPaymentMethods,
      'lastTransactionAt': lastTransactionAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: map['id'] ?? '',
      walletId: map['walletId'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      walletNumber: map['walletNumber'] ?? '',
      walletName: map['walletName'] ?? '',
      walletType: map['walletType'] ?? WalletConstants.studentWallet,
      walletStatus: map['walletStatus'] ?? WalletConstants.inactive,
      currency: map['currency'] ?? WalletConstants.defaultCurrency,
      availableBalance: (map['availableBalance'] ?? 0.0).toDouble(),
      blockedBalance: (map['blockedBalance'] ?? 0.0).toDouble(),
      pendingBalance: (map['pendingBalance'] ?? 0.0).toDouble(),
      totalBalance: (map['totalBalance'] ?? 0.0).toDouble(),
      totalEarned: (map['totalEarned'] ?? 0.0).toDouble(),
      totalSpent: (map['totalSpent'] ?? 0.0).toDouble(),
      totalRefunded: (map['totalRefunded'] ?? 0.0).toDouble(),
      totalCashback: (map['totalCashback'] ?? 0.0).toDouble(),
      totalRewardsValue: (map['totalRewardsValue'] ?? 0.0).toDouble(),
      rewardPoints: map['rewardPoints']?.toInt() ?? 0,
      lifetimeRewardPoints: map['lifetimeRewardPoints']?.toInt() ?? 0,
      redeemedRewardPoints: map['redeemedRewardPoints']?.toInt() ?? 0,
      pendingRewardPoints: map['pendingRewardPoints']?.toInt() ?? 0,
      isActive: map['isActive'] ?? false,
      isVerified: map['isVerified'] ?? false,
      isFrozen: map['isFrozen'] ?? false,
      isCampusWallet: map['isCampusWallet'] ?? false,
      allowRecharge: map['allowRecharge'] ?? true,
      allowTransfer: map['allowTransfer'] ?? false,
      allowWithdraw: map['allowWithdraw'] ?? false,
      autoRedeemRewards: map['autoRedeemRewards'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      linkedPaymentMethods: List<String>.from(map['linkedPaymentMethods'] ?? []),
      lastTransactionAt: map['lastTransactionAt'] != null 
          ? DateTime.parse(map['lastTransactionAt']) 
          : DateTime.now(),
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt']) 
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory WalletModel.fromJson(String source) => WalletModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static WalletModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return WalletModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get _currencySymbol => currency == 'INR' ? '₹' : (currency == 'USD' ? '\$' : currency);

  String get formattedAvailableBalance => '$_currencySymbol${availableBalance.toStringAsFixed(2)}';
  String get formattedBlockedBalance => '$_currencySymbol${blockedBalance.toStringAsFixed(2)}';
  String get formattedPendingBalance => '$_currencySymbol${pendingBalance.toStringAsFixed(2)}';
  String get formattedTotalBalance => '$_currencySymbol${totalBalance.toStringAsFixed(2)}';
  String get formattedTotalEarned => '$_currencySymbol${totalEarned.toStringAsFixed(2)}';
  String get formattedTotalSpent => '$_currencySymbol${totalSpent.toStringAsFixed(2)}';
  String get formattedCashback => '$_currencySymbol${totalCashback.toStringAsFixed(2)}';
  String get formattedRewardPoints => rewardPoints.toString();
  String get formattedLifetimeRewards => lifetimeRewardPoints.toString();

  String get displayWalletName => walletName.isNotEmpty ? walletName : 'Primary Wallet';
  String get displayWalletNumber => walletNumber.isNotEmpty ? '**** ${walletNumber.substring(walletNumber.length > 4 ? walletNumber.length - 4 : 0)}' : 'N/A';
  String get displayCurrency => currency;
  String get displayStatus => walletStatus.toUpperCase();

  bool get isHealthy => isActive && !isFrozen;
  bool get hasBalance => availableBalance > 0;
  bool get hasRewards => rewardPoints > 0;

  bool get canRecharge => isHealthy && allowRecharge;
  bool get canTransfer => isHealthy && allowTransfer && hasBalance;
  bool get canWithdraw => isHealthy && allowWithdraw && hasBalance;
  bool get canPurchase => isHealthy && hasBalance;
  bool get canReceiveRefund => isActive;

  String get rewardLevel {
    if (lifetimeRewardPoints > 5000) return 'Platinum';
    if (lifetimeRewardPoints > 2000) return 'Gold';
    if (lifetimeRewardPoints > 500) return 'Silver';
    return 'Bronze';
  }

  double get rewardProgress {
    if (lifetimeRewardPoints > 5000) return 1.0;
    if (lifetimeRewardPoints > 2000) return (lifetimeRewardPoints - 2000) / 3000;
    if (lifetimeRewardPoints > 500) return (lifetimeRewardPoints - 500) / 1500;
    return lifetimeRewardPoints / 500;
  }

  double get rewardPercentage => rewardProgress * 100;

  double get balancePercentage {
    if (totalBalance == 0) return 0.0;
    return (availableBalance / totalBalance) * 100;
  }

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidWallet => walletId.isNotEmpty && walletNumber.isNotEmpty;
  bool get hasValidBalance => availableBalance >= 0 && totalBalance >= (availableBalance + blockedBalance);
  bool get hasValidRewards => rewardPoints >= 0 && lifetimeRewardPoints >= rewardPoints;
  bool get hasValidOwner => userId.isNotEmpty;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  WalletModel deposit(double amount) {
    if (amount <= 0) return this;
    final now = DateTime.now();
    return copyWith(
      availableBalance: availableBalance + amount,
      totalEarned: totalEarned + amount,
      lastTransactionAt: now,
      updatedAt: now,
    ).calculateTotals();
  }

  WalletModel withdraw(double amount) {
    if (amount <= 0 || amount > availableBalance) return this;
    final now = DateTime.now();
    return copyWith(
      availableBalance: availableBalance - amount,
      totalSpent: totalSpent + amount,
      lastTransactionAt: now,
      updatedAt: now,
    ).calculateTotals();
  }

  WalletModel credit(double amount, {bool isRefund = false, bool isCashback = false}) {
    if (amount <= 0) return this;
    final now = DateTime.now();
    return copyWith(
      availableBalance: availableBalance + amount,
      totalEarned: totalEarned + amount,
      totalRefunded: isRefund ? totalRefunded + amount : totalRefunded,
      totalCashback: isCashback ? totalCashback + amount : totalCashback,
      lastTransactionAt: now,
      updatedAt: now,
    ).calculateTotals();
  }

  WalletModel debit(double amount) {
    return withdraw(amount);
  }

  WalletModel freeze() {
    return copyWith(
      isFrozen: true,
      walletStatus: WalletConstants.frozen,
      updatedAt: DateTime.now(),
    );
  }

  WalletModel unfreeze() {
    return copyWith(
      isFrozen: false,
      walletStatus: WalletConstants.active,
      updatedAt: DateTime.now(),
    );
  }

  WalletModel activate() {
    return copyWith(
      isActive: true,
      walletStatus: WalletConstants.active,
      updatedAt: DateTime.now(),
    );
  }

  WalletModel deactivate() {
    return copyWith(
      isActive: false,
      walletStatus: WalletConstants.inactive,
      updatedAt: DateTime.now(),
    );
  }

  WalletModel addRewardPoints(int points) {
    if (points <= 0) return this;
    return copyWith(
      rewardPoints: rewardPoints + points,
      lifetimeRewardPoints: lifetimeRewardPoints + points,
      updatedAt: DateTime.now(),
    );
  }

  WalletModel redeemRewardPoints(int points, double value) {
    if (points <= 0 || points > rewardPoints) return this;
    return copyWith(
      rewardPoints: rewardPoints - points,
      redeemedRewardPoints: redeemedRewardPoints + points,
      totalRewardsValue: totalRewardsValue + value,
      updatedAt: DateTime.now(),
    );
  }

  WalletModel refund(double amount) {
    return credit(amount, isRefund: true);
  }

  WalletModel resetWallet() {
    return WalletModel.empty().copyWith(
      id: id,
      walletId: walletId,
      userId: userId,
      studentId: studentId,
      walletNumber: walletNumber,
      createdAt: createdAt,
    );
  }

  WalletModel calculateTotals() {
    return copyWith(
      totalBalance: availableBalance + blockedBalance + pendingBalance,
    );
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Internal calculations are handled directly in utility methods or getters.
  
  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'WalletModel(id: $id, userId: $userId, balance: $availableBalance, points: $rewardPoints)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WalletModel && 
      other.id == id && 
      other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
