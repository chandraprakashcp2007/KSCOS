import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class TransactionConstants {
  // Transaction Types
  static const String credit = 'credit';
  static const String debit = 'debit';
  static const String refund = 'refund';
  static const String cashback = 'cashback';
  static const String reward = 'reward';

  // Payment Methods
  static const String wallet = 'wallet';
  static const String upi = 'upi';
  static const String card = 'card';
  static const String netBanking = 'net_banking';

  // Statuses
  static const String success = 'success';
  static const String pending = 'pending';
  static const String failed = 'failed';
  static const String reversed = 'reversed';
  static const String refunded = 'refunded';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a financial transaction in the KSCOS system.
class TransactionModel {
  // Fields
  final String id;
  final String transactionId;
  final String referenceNumber;
  final String orderId;
  final String paymentId;
  final String walletId;
  final String invoiceNumber;
  final String userId;
  final String studentId;
  final String shopId;
  final String shopName;
  final String title;
  final String description;
  final String transactionType;
  final String transactionCategory;
  final String paymentMethod;
  final String paymentGateway;
  final String currency;
  final String status;
  final String source;
  final String destination;
  final String remarks;
  final double amount;
  final double tax;
  final double serviceCharge;
  final double processingFee;
  final double discount;
  final double cashback;
  final double rewardPointsEarned;
  final double rewardPointsRedeemed;
  final double openingBalance;
  final double closingBalance;
  final double availableBalance;
  final bool isCredit;
  final bool isDebit;
  final bool isSuccessful;
  final bool isPending;
  final bool isFailed;
  final bool isRefunded;
  final bool isReversed;
  final bool isVerified;
  final bool isCampusWallet;
  final bool notificationSent;
  final bool receiptGenerated;
  final Map<String, dynamic> metadata;
  final Map<String, dynamic> gatewayResponse;
  final DateTime transactionTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants Accessors
  static const String creditType = TransactionConstants.credit;
  static const String debitType = TransactionConstants.debit;
  static const String refundType = TransactionConstants.refund;
  static const String cashbackType = TransactionConstants.cashback;
  static const String rewardType = TransactionConstants.reward;
  static const String walletMethod = TransactionConstants.wallet;
  static const String upiMethod = TransactionConstants.upi;
  static const String cardMethod = TransactionConstants.card;
  static const String netBankingMethod = TransactionConstants.netBanking;
  static const String statusSuccess = TransactionConstants.success;
  static const String statusPending = TransactionConstants.pending;
  static const String statusFailed = TransactionConstants.failed;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const TransactionModel({
    required this.id,
    required this.transactionId,
    required this.referenceNumber,
    required this.orderId,
    required this.paymentId,
    required this.walletId,
    required this.invoiceNumber,
    required this.userId,
    required this.studentId,
    required this.shopId,
    required this.shopName,
    required this.title,
    required this.description,
    required this.transactionType,
    required this.transactionCategory,
    required this.paymentMethod,
    required this.paymentGateway,
    required this.currency,
    required this.status,
    required this.source,
    required this.destination,
    required this.remarks,
    required this.amount,
    required this.tax,
    required this.serviceCharge,
    required this.processingFee,
    required this.discount,
    required this.cashback,
    required this.rewardPointsEarned,
    required this.rewardPointsRedeemed,
    required this.openingBalance,
    required this.closingBalance,
    required this.availableBalance,
    required this.isCredit,
    required this.isDebit,
    required this.isSuccessful,
    required this.isPending,
    required this.isFailed,
    required this.isRefunded,
    required this.isReversed,
    required this.isVerified,
    required this.isCampusWallet,
    required this.notificationSent,
    required this.receiptGenerated,
    required this.metadata,
    required this.gatewayResponse,
    required this.transactionTime,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionModel.empty() {
    final now = DateTime.now();
    return TransactionModel(
      id: '',
      transactionId: '',
      referenceNumber: '',
      orderId: '',
      paymentId: '',
      walletId: '',
      invoiceNumber: '',
      userId: '',
      studentId: '',
      shopId: '',
      shopName: '',
      title: '',
      description: '',
      transactionType: '',
      transactionCategory: '',
      paymentMethod: '',
      paymentGateway: '',
      currency: 'INR',
      status: statusPending,
      source: '',
      destination: '',
      remarks: '',
      amount: 0.0,
      tax: 0.0,
      serviceCharge: 0.0,
      processingFee: 0.0,
      discount: 0.0,
      cashback: 0.0,
      rewardPointsEarned: 0.0,
      rewardPointsRedeemed: 0.0,
      openingBalance: 0.0,
      closingBalance: 0.0,
      availableBalance: 0.0,
      isCredit: false,
      isDebit: false,
      isSuccessful: false,
      isPending: true,
      isFailed: false,
      isRefunded: false,
      isReversed: false,
      isVerified: false,
      isCampusWallet: false,
      notificationSent: false,
      receiptGenerated: false,
      metadata: {},
      gatewayResponse: {},
      transactionTime: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory TransactionModel.sample() {
    final now = DateTime.now();
    return TransactionModel.empty().copyWith(
      id: 'tx_123',
      transactionId: 'TXN-990022',
      referenceNumber: 'REF-001',
      title: 'Coffee at Café',
      amount: 150.0,
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      transactionTime: now,
    );
  }

  factory TransactionModel.credit({
    required String title,
    required double amount,
    required String userId,
    required String walletId,
  }) {
    final now = DateTime.now();
    return TransactionModel.empty().copyWith(
      title: title,
      amount: amount,
      userId: userId,
      walletId: walletId,
      transactionType: creditType,
      isCredit: true,
      isDebit: false,
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      transactionTime: now,
    );
  }

  factory TransactionModel.debit({
    required String title,
    required double amount,
    required String userId,
    required String walletId,
  }) {
    final now = DateTime.now();
    return TransactionModel.empty().copyWith(
      title: title,
      amount: amount,
      userId: userId,
      walletId: walletId,
      transactionType: debitType,
      isCredit: false,
      isDebit: true,
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      transactionTime: now,
    );
  }

  factory TransactionModel.refund({
    required String originalTxId,
    required double amount,
  }) {
    final now = DateTime.now();
    return TransactionModel.empty().copyWith(
      title: 'Refund for $originalTxId',
      amount: amount,
      transactionType: refundType,
      isCredit: true,
      isDebit: false,
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      isRefunded: true,
      transactionTime: now,
    );
  }

  factory TransactionModel.cashback({
    required double amount,
    required String userId,
  }) {
    final now = DateTime.now();
    return TransactionModel.empty().copyWith(
      title: 'Cashback Earned',
      amount: amount,
      userId: userId,
      transactionType: cashbackType,
      isCredit: true,
      isDebit: false,
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      transactionTime: now,
    );
  }

  factory TransactionModel.reward({
    required double points,
    required String userId,
  }) {
    final now = DateTime.now();
    return TransactionModel.empty().copyWith(
      title: 'Reward Points Added',
      rewardPointsEarned: points,
      userId: userId,
      transactionType: rewardType,
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      transactionTime: now,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  TransactionModel copyWith({
    String? id,
    String? transactionId,
    String? referenceNumber,
    String? orderId,
    String? paymentId,
    String? walletId,
    String? invoiceNumber,
    String? userId,
    String? studentId,
    String? shopId,
    String? shopName,
    String? title,
    String? description,
    String? transactionType,
    String? transactionCategory,
    String? paymentMethod,
    String? paymentGateway,
    String? currency,
    String? status,
    String? source,
    String? destination,
    String? remarks,
    double? amount,
    double? tax,
    double? serviceCharge,
    double? processingFee,
    double? discount,
    double? cashback,
    double? rewardPointsEarned,
    double? rewardPointsRedeemed,
    double? openingBalance,
    double? closingBalance,
    double? availableBalance,
    bool? isCredit,
    bool? isDebit,
    bool? isSuccessful,
    bool? isPending,
    bool? isFailed,
    bool? isRefunded,
    bool? isReversed,
    bool? isVerified,
    bool? isCampusWallet,
    bool? notificationSent,
    bool? receiptGenerated,
    Map<String, dynamic>? metadata,
    Map<String, dynamic>? gatewayResponse,
    DateTime? transactionTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      orderId: orderId ?? this.orderId,
      paymentId: paymentId ?? this.paymentId,
      walletId: walletId ?? this.walletId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      title: title ?? this.title,
      description: description ?? this.description,
      transactionType: transactionType ?? this.transactionType,
      transactionCategory: transactionCategory ?? this.transactionCategory,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentGateway: paymentGateway ?? this.paymentGateway,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      source: source ?? this.source,
      destination: destination ?? this.destination,
      remarks: remarks ?? this.remarks,
      amount: amount ?? this.amount,
      tax: tax ?? this.tax,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      processingFee: processingFee ?? this.processingFee,
      discount: discount ?? this.discount,
      cashback: cashback ?? this.cashback,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      rewardPointsRedeemed: rewardPointsRedeemed ?? this.rewardPointsRedeemed,
      openingBalance: openingBalance ?? this.openingBalance,
      closingBalance: closingBalance ?? this.closingBalance,
      availableBalance: availableBalance ?? this.availableBalance,
      isCredit: isCredit ?? this.isCredit,
      isDebit: isDebit ?? this.isDebit,
      isSuccessful: isSuccessful ?? this.isSuccessful,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
      isRefunded: isRefunded ?? this.isRefunded,
      isReversed: isReversed ?? this.isReversed,
      isVerified: isVerified ?? this.isVerified,
      isCampusWallet: isCampusWallet ?? this.isCampusWallet,
      notificationSent: notificationSent ?? this.notificationSent,
      receiptGenerated: receiptGenerated ?? this.receiptGenerated,
      metadata: metadata ?? this.metadata,
      gatewayResponse: gatewayResponse ?? this.gatewayResponse,
      transactionTime: transactionTime ?? this.transactionTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transactionId': transactionId,
      'referenceNumber': referenceNumber,
      'orderId': orderId,
      'paymentId': paymentId,
      'walletId': walletId,
      'invoiceNumber': invoiceNumber,
      'userId': userId,
      'studentId': studentId,
      'shopId': shopId,
      'shopName': shopName,
      'title': title,
      'description': description,
      'transactionType': transactionType,
      'transactionCategory': transactionCategory,
      'paymentMethod': paymentMethod,
      'paymentGateway': paymentGateway,
      'currency': currency,
      'status': status,
      'source': source,
      'destination': destination,
      'remarks': remarks,
      'amount': amount,
      'tax': tax,
      'serviceCharge': serviceCharge,
      'processingFee': processingFee,
      'discount': discount,
      'cashback': cashback,
      'rewardPointsEarned': rewardPointsEarned,
      'rewardPointsRedeemed': rewardPointsRedeemed,
      'openingBalance': openingBalance,
      'closingBalance': closingBalance,
      'availableBalance': availableBalance,
      'isCredit': isCredit,
      'isDebit': isDebit,
      'isSuccessful': isSuccessful,
      'isPending': isPending,
      'isFailed': isFailed,
      'isRefunded': isRefunded,
      'isReversed': isReversed,
      'isVerified': isVerified,
      'isCampusWallet': isCampusWallet,
      'notificationSent': notificationSent,
      'receiptGenerated': receiptGenerated,
      'metadata': metadata,
      'gatewayResponse': gatewayResponse,
      'transactionTime': transactionTime.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      transactionId: map['transactionId'] ?? '',
      referenceNumber: map['referenceNumber'] ?? '',
      orderId: map['orderId'] ?? '',
      paymentId: map['paymentId'] ?? '',
      walletId: map['walletId'] ?? '',
      invoiceNumber: map['invoiceNumber'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      shopId: map['shopId'] ?? '',
      shopName: map['shopName'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      transactionType: map['transactionType'] ?? '',
      transactionCategory: map['transactionCategory'] ?? '',
      paymentMethod: map['paymentMethod'] ?? '',
      paymentGateway: map['paymentGateway'] ?? '',
      currency: map['currency'] ?? 'INR',
      status: map['status'] ?? statusPending,
      source: map['source'] ?? '',
      destination: map['destination'] ?? '',
      remarks: map['remarks'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
      serviceCharge: (map['serviceCharge'] ?? 0.0).toDouble(),
      processingFee: (map['processingFee'] ?? 0.0).toDouble(),
      discount: (map['discount'] ?? 0.0).toDouble(),
      cashback: (map['cashback'] ?? 0.0).toDouble(),
      rewardPointsEarned: (map['rewardPointsEarned'] ?? 0.0).toDouble(),
      rewardPointsRedeemed: (map['rewardPointsRedeemed'] ?? 0.0).toDouble(),
      openingBalance: (map['openingBalance'] ?? 0.0).toDouble(),
      closingBalance: (map['closingBalance'] ?? 0.0).toDouble(),
      availableBalance: (map['availableBalance'] ?? 0.0).toDouble(),
      isCredit: map['isCredit'] ?? false,
      isDebit: map['isDebit'] ?? false,
      isSuccessful: map['isSuccessful'] ?? false,
      isPending: map['isPending'] ?? false,
      isFailed: map['isFailed'] ?? false,
      isRefunded: map['isRefunded'] ?? false,
      isReversed: map['isReversed'] ?? false,
      isVerified: map['isVerified'] ?? false,
      isCampusWallet: map['isCampusWallet'] ?? false,
      notificationSent: map['notificationSent'] ?? false,
      receiptGenerated: map['receiptGenerated'] ?? false,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      gatewayResponse: Map<String, dynamic>.from(map['gatewayResponse'] ?? {}),
      transactionTime: map['transactionTime'] != null 
          ? DateTime.parse(map['transactionTime']) 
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

  factory TransactionModel.fromJson(String source) => TransactionModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static TransactionModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return TransactionModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get _currencySymbol => currency == 'INR' ? '₹' : (currency == 'USD' ? '\$' : currency);

  String get formattedAmount => '${isDebit ? "-" : "+"}$_currencySymbol${amount.toStringAsFixed(2)}';
  String get formattedOpeningBalance => '$_currencySymbol${openingBalance.toStringAsFixed(2)}';
  String get formattedClosingBalance => '$_currencySymbol${closingBalance.toStringAsFixed(2)}';
  String get formattedAvailableBalance => '$_currencySymbol${availableBalance.toStringAsFixed(2)}';
  String get formattedCashback => '$_currencySymbol${cashback.toStringAsFixed(2)}';
  String get formattedRewardPoints => rewardPointsEarned.toStringAsFixed(0);
  String get formattedTax => '$_currencySymbol${tax.toStringAsFixed(2)}';
  String get formattedFee => '$_currencySymbol${(serviceCharge + processingFee).toStringAsFixed(2)}';

  String get formattedDate {
    return '${transactionTime.day}/${transactionTime.month}/${transactionTime.year}';
  }

  String get displayStatus => status.toUpperCase();
  String get displayType => transactionType.toUpperCase();
  String get displayCategory => transactionCategory.replaceAll('_', ' ').toUpperCase();
  String get displayPaymentMethod => paymentMethod.replaceAll('_', ' ').toUpperCase();
  String get displayGateway => paymentGateway.toUpperCase();
  String get displayReference => referenceNumber.isNotEmpty ? referenceNumber : 'N/A';
  String get displayInvoice => invoiceNumber.isNotEmpty ? invoiceNumber : 'N/A';
  String get displayDescription => description.isNotEmpty ? description : title;

  bool get isIncome => isCredit || transactionType == creditType;
  bool get isExpense => isDebit || transactionType == debitType;

  bool get canRefund => isSuccessful && !isRefunded && isDebit;
  bool get canReverse => isPending && !isReversed;
  bool get canDownloadReceipt => isSuccessful && receiptGenerated;
  bool get canGenerateInvoice => isSuccessful && invoiceNumber.isNotEmpty;

  bool get hasGateway => paymentGateway.isNotEmpty;
  bool get hasMetadata => metadata.isNotEmpty;

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidAmount => amount > 0 || rewardPointsEarned > 0 || rewardPointsRedeemed > 0;
  bool get hasValidWallet => walletId.isNotEmpty;
  bool get hasValidOrder => orderId.isNotEmpty || transactionType == creditType;
  bool get hasValidPayment => paymentId.isNotEmpty || paymentMethod == walletMethod;
  bool get hasValidStatus {
    return [statusSuccess, statusPending, statusFailed, TransactionConstants.reversed, TransactionConstants.refunded].contains(status);
  }

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  TransactionModel markPending() {
    return copyWith(
      status: statusPending,
      isPending: true,
      isSuccessful: false,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel markSuccess() {
    return copyWith(
      status: statusSuccess,
      isSuccessful: true,
      isPending: false,
      isFailed: false,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel markFailed({String? reason}) {
    Map<String, dynamic> newMeta = Map.from(metadata);
    if (reason != null) newMeta['failure_reason'] = reason;
    return copyWith(
      status: statusFailed,
      isFailed: true,
      isPending: false,
      isSuccessful: false,
      metadata: newMeta,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel markRefunded() {
    return copyWith(
      status: TransactionConstants.refunded,
      isRefunded: true,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel markReversed() {
    return copyWith(
      status: TransactionConstants.reversed,
      isReversed: true,
      isPending: false,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel verify() {
    return copyWith(
      isVerified: true,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel generateReceipt() {
    return copyWith(
      receiptGenerated: true,
      updatedAt: DateTime.now(),
    );
  }

  TransactionModel generateInvoice(String number) {
    return copyWith(
      invoiceNumber: number,
      updatedAt: DateTime.now(),
    );
  }

  double calculateNetAmount() {
    if (isCredit) {
      return amount - tax - serviceCharge - processingFee;
    } else {
      return amount + tax + serviceCharge + processingFee;
    }
  }

  TransactionModel updateBalance({required double opening, required double closing}) {
    return copyWith(
      openingBalance: opening,
      closingBalance: closing,
      availableBalance: closing,
      updatedAt: DateTime.now(),
    );
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Internal calculations are minimal and handled within utility methods or getters.

  // ====================================================
  // OVERRIDES
  // ==================== ================================

  @override
  String toString() {
    return 'TransactionModel(id: $id, type: $transactionType, amount: $amount, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransactionModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
