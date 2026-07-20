import 'dart:convert';

// ====================================================
// CONSTANTS
// ====================================================

class PaymentConstants {
  // Payment Methods
  static const String upi = 'upi';
  static const String creditCard = 'credit_card';
  static const String debitCard = 'debit_card';
  static const String netBanking = 'net_banking';
  static const String wallet = 'wallet';
  static const String campusWallet = 'campus_wallet';
  static const String cashOnDelivery = 'cod';

  // Payment Gateways
  static const String razorpay = 'razorpay';
  static const String stripe = 'stripe';
  static const String paypal = 'paypal';

  // Payment Statuses
  static const String success = 'success';
  static const String pending = 'pending';
  static const String failed = 'failed';
  static const String refunded = 'refunded';
  static const String cancelled = 'cancelled';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a payment transaction in the KSCOS system.
class PaymentModel {
  // Fields
  final String id;
  final String paymentId;
  final String orderId;
  final String invoiceNumber;
  final String transactionId;
  final String gatewayTransactionId;
  final String receiptNumber;
  final String userId;
  final String studentId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String paymentMethod;
  final String paymentGateway;
  final String paymentStatus;
  final String currency;
  final String upiId;
  final String qrCode;
  final String cardLastFourDigits;
  final String bankName;
  final String walletName;
  final String couponCode;
  final double subtotal;
  final double discountAmount;
  final double couponDiscount;
  final double taxAmount;
  final double serviceCharge;
  final double deliveryCharge;
  final double packingCharge;
  final double walletUsed;
  final double rewardPointsUsed;
  final double rewardPointsEarned;
  final double refundAmount;
  final double grandTotal;
  final double paidAmount;
  final double pendingAmount;
  final bool isPaid;
  final bool isPending;
  final bool isFailed;
  final bool isRefunded;
  final bool isCancelled;
  final bool isVerified;
  final bool isWalletPayment;
  final bool isRewardPayment;
  final bool isUPIPayment;
  final bool isCardPayment;
  final bool isNetBankingPayment;
  final bool isCashOnDelivery;
  final bool isCampusWallet;
  final bool receiptGenerated;
  final bool invoiceGenerated;
  final Map<String, dynamic> gatewayResponse;
  final Map<String, dynamic> metadata;
  final DateTime initiatedAt;
  final DateTime? paidAt;
  final DateTime? verifiedAt;
  final DateTime? refundedAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants Accessors
  static const String upi = PaymentConstants.upi;
  static const String creditCard = PaymentConstants.creditCard;
  static const String debitCard = PaymentConstants.debitCard;
  static const String netBanking = PaymentConstants.netBanking;
  static const String wallet = PaymentConstants.wallet;
  static const String campusWallet = PaymentConstants.campusWallet;
  static const String cashOnDelivery = PaymentConstants.cashOnDelivery;
  static const String razorpay = PaymentConstants.razorpay;
  static const String stripe = PaymentConstants.stripe;
  static const String paypal = PaymentConstants.paypal;
  
  static const String statusSuccess = PaymentConstants.success;
  static const String statusPending = PaymentConstants.pending;
  static const String statusFailed = PaymentConstants.failed;
  static const String statusRefunded = PaymentConstants.refunded;
  static const String statusCancelled = PaymentConstants.cancelled;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const PaymentModel({
    required this.id,
    required this.paymentId,
    required this.orderId,
    required this.invoiceNumber,
    required this.transactionId,
    required this.gatewayTransactionId,
    required this.receiptNumber,
    required this.userId,
    required this.studentId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.paymentMethod,
    required this.paymentGateway,
    required this.paymentStatus,
    required this.currency,
    required this.upiId,
    required this.qrCode,
    required this.cardLastFourDigits,
    required this.bankName,
    required this.walletName,
    required this.couponCode,
    required this.subtotal,
    required this.discountAmount,
    required this.couponDiscount,
    required this.taxAmount,
    required this.serviceCharge,
    required this.deliveryCharge,
    required this.packingCharge,
    required this.walletUsed,
    required this.rewardPointsUsed,
    required this.rewardPointsEarned,
    required this.refundAmount,
    required this.grandTotal,
    required this.paidAmount,
    required this.pendingAmount,
    required this.isPaid,
    required this.isPending,
    required this.isFailed,
    required this.isRefunded,
    required this.isCancelled,
    required this.isVerified,
    required this.isWalletPayment,
    required this.isRewardPayment,
    required this.isUPIPayment,
    required this.isCardPayment,
    required this.isNetBankingPayment,
    required this.isCashOnDelivery,
    required this.isCampusWallet,
    required this.receiptGenerated,
    required this.invoiceGenerated,
    required this.gatewayResponse,
    required this.metadata,
    required this.initiatedAt,
    this.paidAt,
    this.verifiedAt,
    this.refundedAt,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentModel.empty() {
    final now = DateTime.now();
    return PaymentModel(
      id: '',
      paymentId: '',
      orderId: '',
      invoiceNumber: '',
      transactionId: '',
      gatewayTransactionId: '',
      receiptNumber: '',
      userId: '',
      studentId: '',
      customerName: '',
      customerEmail: '',
      customerPhone: '',
      paymentMethod: '',
      paymentGateway: '',
      paymentStatus: statusPending,
      currency: 'INR',
      upiId: '',
      qrCode: '',
      cardLastFourDigits: '',
      bankName: '',
      walletName: '',
      couponCode: '',
      subtotal: 0.0,
      discountAmount: 0.0,
      couponDiscount: 0.0,
      taxAmount: 0.0,
      serviceCharge: 0.0,
      deliveryCharge: 0.0,
      packingCharge: 0.0,
      walletUsed: 0.0,
      rewardPointsUsed: 0.0,
      rewardPointsEarned: 0.0,
      refundAmount: 0.0,
      grandTotal: 0.0,
      paidAmount: 0.0,
      pendingAmount: 0.0,
      isPaid: false,
      isPending: true,
      isFailed: false,
      isRefunded: false,
      isCancelled: false,
      isVerified: false,
      isWalletPayment: false,
      isRewardPayment: false,
      isUPIPayment: false,
      isCardPayment: false,
      isNetBankingPayment: false,
      isCashOnDelivery: false,
      isCampusWallet: false,
      receiptGenerated: false,
      invoiceGenerated: false,
      gatewayResponse: {},
      metadata: {},
      initiatedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory PaymentModel.sample() {
    final now = DateTime.now();
    return PaymentModel.empty().copyWith(
      id: 'pay_123',
      orderId: 'ord_456',
      customerName: 'Rahul Kumar',
      grandTotal: 500.0,
      initiatedAt: now,
    );
  }

  factory PaymentModel.success() {
    final now = DateTime.now();
    return PaymentModel.empty().copyWith(
      paymentStatus: statusSuccess,
      isPaid: true,
      isPending: false,
      paidAt: now,
    );
  }

  factory PaymentModel.pending() {
    return PaymentModel.empty().copyWith(paymentStatus: statusPending);
  }

  factory PaymentModel.failed() {
    return PaymentModel.empty().copyWith(
      paymentStatus: statusFailed,
      isFailed: true,
      isPending: false,
    );
  }

  factory PaymentModel.refunded() {
    final now = DateTime.now();
    return PaymentModel.empty().copyWith(
      paymentStatus: statusRefunded,
      isRefunded: true,
      refundedAt: now,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  PaymentModel copyWith({
    String? id,
    String? paymentId,
    String? orderId,
    String? invoiceNumber,
    String? transactionId,
    String? gatewayTransactionId,
    String? receiptNumber,
    String? userId,
    String? studentId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? paymentMethod,
    String? paymentGateway,
    String? paymentStatus,
    String? currency,
    String? upiId,
    String? qrCode,
    String? cardLastFourDigits,
    String? bankName,
    String? walletName,
    String? couponCode,
    double? subtotal,
    double? discountAmount,
    double? couponDiscount,
    double? taxAmount,
    double? serviceCharge,
    double? deliveryCharge,
    double? packingCharge,
    double? walletUsed,
    double? rewardPointsUsed,
    double? rewardPointsEarned,
    double? refundAmount,
    double? grandTotal,
    double? paidAmount,
    double? pendingAmount,
    bool? isPaid,
    bool? isPending,
    bool? isFailed,
    bool? isRefunded,
    bool? isCancelled,
    bool? isVerified,
    bool? isWalletPayment,
    bool? isRewardPayment,
    bool? isUPIPayment,
    bool? isCardPayment,
    bool? isNetBankingPayment,
    bool? isCashOnDelivery,
    bool? isCampusWallet,
    bool? receiptGenerated,
    bool? invoiceGenerated,
    Map<String, dynamic>? gatewayResponse,
    Map<String, dynamic>? metadata,
    DateTime? initiatedAt,
    DateTime? paidAt,
    DateTime? verifiedAt,
    DateTime? refundedAt,
    DateTime? cancelledAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      transactionId: transactionId ?? this.transactionId,
      gatewayTransactionId: gatewayTransactionId ?? this.gatewayTransactionId,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentGateway: paymentGateway ?? this.paymentGateway,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      currency: currency ?? this.currency,
      upiId: upiId ?? this.upiId,
      qrCode: qrCode ?? this.qrCode,
      cardLastFourDigits: cardLastFourDigits ?? this.cardLastFourDigits,
      bankName: bankName ?? this.bankName,
      walletName: walletName ?? this.walletName,
      couponCode: couponCode ?? this.couponCode,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      couponDiscount: couponDiscount ?? this.couponDiscount,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      packingCharge: packingCharge ?? this.packingCharge,
      walletUsed: walletUsed ?? this.walletUsed,
      rewardPointsUsed: rewardPointsUsed ?? this.rewardPointsUsed,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      refundAmount: refundAmount ?? this.refundAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      paidAmount: paidAmount ?? this.paidAmount,
      pendingAmount: pendingAmount ?? this.pendingAmount,
      isPaid: isPaid ?? this.isPaid,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
      isRefunded: isRefunded ?? this.isRefunded,
      isCancelled: isCancelled ?? this.isCancelled,
      isVerified: isVerified ?? this.isVerified,
      isWalletPayment: isWalletPayment ?? this.isWalletPayment,
      isRewardPayment: isRewardPayment ?? this.isRewardPayment,
      isUPIPayment: isUPIPayment ?? this.isUPIPayment,
      isCardPayment: isCardPayment ?? this.isCardPayment,
      isNetBankingPayment: isNetBankingPayment ?? this.isNetBankingPayment,
      isCashOnDelivery: isCashOnDelivery ?? this.isCashOnDelivery,
      isCampusWallet: isCampusWallet ?? this.isCampusWallet,
      receiptGenerated: receiptGenerated ?? this.receiptGenerated,
      invoiceGenerated: invoiceGenerated ?? this.invoiceGenerated,
      gatewayResponse: gatewayResponse ?? this.gatewayResponse,
      metadata: metadata ?? this.metadata,
      initiatedAt: initiatedAt ?? this.initiatedAt,
      paidAt: paidAt ?? this.paidAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      refundedAt: refundedAt ?? this.refundedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'paymentId': paymentId,
      'orderId': orderId,
      'invoiceNumber': invoiceNumber,
      'transactionId': transactionId,
      'gatewayTransactionId': gatewayTransactionId,
      'receiptNumber': receiptNumber,
      'userId': userId,
      'studentId': studentId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'paymentMethod': paymentMethod,
      'paymentGateway': paymentGateway,
      'paymentStatus': paymentStatus,
      'currency': currency,
      'upiId': upiId,
      'qrCode': qrCode,
      'cardLastFourDigits': cardLastFourDigits,
      'bankName': bankName,
      'walletName': walletName,
      'couponCode': couponCode,
      'subtotal': subtotal,
      'discountAmount': discountAmount,
      'couponDiscount': couponDiscount,
      'taxAmount': taxAmount,
      'serviceCharge': serviceCharge,
      'deliveryCharge': deliveryCharge,
      'packingCharge': packingCharge,
      'walletUsed': walletUsed,
      'rewardPointsUsed': rewardPointsUsed,
      'rewardPointsEarned': rewardPointsEarned,
      'refundAmount': refundAmount,
      'grandTotal': grandTotal,
      'paidAmount': paidAmount,
      'pendingAmount': pendingAmount,
      'isPaid': isPaid,
      'isPending': isPending,
      'isFailed': isFailed,
      'isRefunded': isRefunded,
      'isCancelled': isCancelled,
      'isVerified': isVerified,
      'isWalletPayment': isWalletPayment,
      'isRewardPayment': isRewardPayment,
      'isUPIPayment': isUPIPayment,
      'isCardPayment': isCardPayment,
      'isNetBankingPayment': isNetBankingPayment,
      'isCashOnDelivery': isCashOnDelivery,
      'isCampusWallet': isCampusWallet,
      'receiptGenerated': receiptGenerated,
      'invoiceGenerated': invoiceGenerated,
      'gatewayResponse': gatewayResponse,
      'metadata': metadata,
      'initiatedAt': initiatedAt.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'refundedAt': refundedAt?.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] ?? '',
      paymentId: map['paymentId'] ?? '',
      orderId: map['orderId'] ?? '',
      invoiceNumber: map['invoiceNumber'] ?? '',
      transactionId: map['transactionId'] ?? '',
      gatewayTransactionId: map['gatewayTransactionId'] ?? '',
      receiptNumber: map['receiptNumber'] ?? '',
      userId: map['userId'] ?? '',
      studentId: map['studentId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerEmail: map['customerEmail'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      paymentMethod: map['paymentMethod'] ?? '',
      paymentGateway: map['paymentGateway'] ?? '',
      paymentStatus: map['paymentStatus'] ?? statusPending,
      currency: map['currency'] ?? 'INR',
      upiId: map['upiId'] ?? '',
      qrCode: map['qrCode'] ?? '',
      cardLastFourDigits: map['cardLastFourDigits'] ?? '',
      bankName: map['bankName'] ?? '',
      walletName: map['walletName'] ?? '',
      couponCode: map['couponCode'] ?? '',
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      couponDiscount: (map['couponDiscount'] ?? 0.0).toDouble(),
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      serviceCharge: (map['serviceCharge'] ?? 0.0).toDouble(),
      deliveryCharge: (map['deliveryCharge'] ?? 0.0).toDouble(),
      packingCharge: (map['packingCharge'] ?? 0.0).toDouble(),
      walletUsed: (map['walletUsed'] ?? 0.0).toDouble(),
      rewardPointsUsed: (map['rewardPointsUsed'] ?? 0.0).toDouble(),
      rewardPointsEarned: (map['rewardPointsEarned'] ?? 0.0).toDouble(),
      refundAmount: (map['refundAmount'] ?? 0.0).toDouble(),
      grandTotal: (map['grandTotal'] ?? 0.0).toDouble(),
      paidAmount: (map['paidAmount'] ?? 0.0).toDouble(),
      pendingAmount: (map['pendingAmount'] ?? 0.0).toDouble(),
      isPaid: map['isPaid'] ?? false,
      isPending: map['isPending'] ?? false,
      isFailed: map['isFailed'] ?? false,
      isRefunded: map['isRefunded'] ?? false,
      isCancelled: map['isCancelled'] ?? false,
      isVerified: map['isVerified'] ?? false,
      isWalletPayment: map['isWalletPayment'] ?? false,
      isRewardPayment: map['isRewardPayment'] ?? false,
      isUPIPayment: map['isUPIPayment'] ?? false,
      isCardPayment: map['isCardPayment'] ?? false,
      isNetBankingPayment: map['isNetBankingPayment'] ?? false,
      isCashOnDelivery: map['isCashOnDelivery'] ?? false,
      isCampusWallet: map['isCampusWallet'] ?? false,
      receiptGenerated: map['receiptGenerated'] ?? false,
      invoiceGenerated: map['invoiceGenerated'] ?? false,
      gatewayResponse: Map<String, dynamic>.from(map['gatewayResponse'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      initiatedAt: map['initiatedAt'] != null ? DateTime.parse(map['initiatedAt']) : DateTime.now(),
      paidAt: map['paidAt'] != null ? DateTime.parse(map['paidAt']) : null,
      verifiedAt: map['verifiedAt'] != null ? DateTime.parse(map['verifiedAt']) : null,
      refundedAt: map['refundedAt'] != null ? DateTime.parse(map['refundedAt']) : null,
      cancelledAt: map['cancelledAt'] != null ? DateTime.parse(map['cancelledAt']) : null,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory PaymentModel.fromJson(String source) => PaymentModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static PaymentModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return PaymentModel.fromMap(map);
  }

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get _currencySymbol => currency == 'INR' ? '₹' : (currency == 'USD' ? '\$' : currency);

  String get formattedSubtotal => '$_currencySymbol${subtotal.toStringAsFixed(2)}';
  String get formattedGrandTotal => '$_currencySymbol${grandTotal.toStringAsFixed(2)}';
  String get formattedPaidAmount => '$_currencySymbol${paidAmount.toStringAsFixed(2)}';
  String get formattedPendingAmount => '$_currencySymbol${pendingAmount.toStringAsFixed(2)}';
  String get formattedRefundAmount => '$_currencySymbol${refundAmount.toStringAsFixed(2)}';
  String get formattedTax => '$_currencySymbol${taxAmount.toStringAsFixed(2)}';
  String get formattedDiscount => '$_currencySymbol${(discountAmount + couponDiscount).toStringAsFixed(2)}';
  String get formattedWalletUsed => '$_currencySymbol${walletUsed.toStringAsFixed(2)}';
  String get formattedRewardPoints => rewardPointsEarned.toStringAsFixed(0);

  String get formattedPaymentDate {
    if (paidAt == null) return 'Pending';
    return '${paidAt!.day}/${paidAt!.month}/${paidAt!.year}';
  }

  String get formattedPaymentMethod => paymentMethod.replaceAll('_', ' ').toUpperCase();
  String get formattedGateway => paymentGateway.toUpperCase();
  
  String get displayStatus => paymentStatus.toUpperCase();
  String get displayCurrency => currency;
  String get displayTransaction => transactionId.isNotEmpty ? transactionId : 'N/A';
  String get displayInvoice => invoiceNumber.isNotEmpty ? invoiceNumber : 'N/A';
  String get displayReceipt => receiptNumber.isNotEmpty ? receiptNumber : 'N/A';
  String get displayUPI => upiId.isNotEmpty ? upiId : 'N/A';
  String get displayBank => bankName.isNotEmpty ? bankName : 'N/A';
  String get displayWallet => walletName.isNotEmpty ? walletName : (isCampusWallet ? 'Campus Wallet' : 'N/A');

  bool get isSuccess => paymentStatus == statusSuccess;
  bool get isFailure => paymentStatus == statusFailed || isFailed;
  bool get isWaiting => paymentStatus == statusPending || isPending;

  bool get canRefund => isPaid && !isRefunded && !isCancelled;
  bool get canRetry => isFailure || isCancelled;
  bool get canDownloadInvoice => isPaid && invoiceGenerated;
  bool get canDownloadReceipt => isPaid && receiptGenerated;
  bool get canVerifyPayment => isPending && transactionId.isNotEmpty;

  double get paymentProgress {
    if (isPaid) return 1.0;
    if (isPending) return 0.5;
    return 0.0;
  }

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidAmount => grandTotal >= 0;
  bool get hasValidGateway => paymentGateway.isNotEmpty;
  bool get hasValidTransaction => transactionId.isNotEmpty || gatewayTransactionId.isNotEmpty;
  bool get hasValidCustomer => userId.isNotEmpty && customerName.isNotEmpty;
  bool get hasValidOrder => orderId.isNotEmpty;
  bool get hasValidCurrency => currency.length == 3;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  PaymentModel markPending() {
    return copyWith(
      paymentStatus: statusPending,
      isPending: true,
      isPaid: false,
      updatedAt: DateTime.now(),
    );
  }

  PaymentModel markSuccess({String? transId, double? amount}) {
    final now = DateTime.now();
    return copyWith(
      paymentStatus: statusSuccess,
      isPaid: true,
      isPending: false,
      isFailed: false,
      paidAt: now,
      transactionId: transId,
      paidAmount: amount ?? grandTotal,
      pendingAmount: 0.0,
      updatedAt: now,
    );
  }

  PaymentModel markFailed({String? reason}) {
    final now = DateTime.now();
    Map<String, dynamic> newMeta = Map.from(metadata);
    if (reason != null) newMeta['failure_reason'] = reason;

    return copyWith(
      paymentStatus: statusFailed,
      isFailed: true,
      isPending: false,
      isPaid: false,
      metadata: newMeta,
      updatedAt: now,
    );
  }

  PaymentModel markRefunded({double? amount}) {
    final now = DateTime.now();
    return copyWith(
      paymentStatus: statusRefunded,
      isRefunded: true,
      refundAmount: amount ?? paidAmount,
      refundedAt: now,
      updatedAt: now,
    );
  }

  PaymentModel markCancelled() {
    final now = DateTime.now();
    return copyWith(
      paymentStatus: statusCancelled,
      isCancelled: true,
      isPending: false,
      cancelledAt: now,
      updatedAt: now,
    );
  }

  PaymentModel verifyPayment() {
    return copyWith(
      isVerified: true,
      verifiedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  PaymentModel generateInvoice(String number) {
    return copyWith(
      invoiceNumber: number,
      invoiceGenerated: true,
      updatedAt: DateTime.now(),
    );
  }

  PaymentModel generateReceipt(String number) {
    return copyWith(
      receiptNumber: number,
      receiptGenerated: true,
      updatedAt: DateTime.now(),
    );
  }

  PaymentModel retryPayment() {
    return markPending().copyWith(
      transactionId: '',
      gatewayTransactionId: '',
      initiatedAt: DateTime.now(),
    );
  }

  PaymentModel updateGatewayResponse(Map<String, dynamic> response) {
    return copyWith(
      gatewayResponse: response,
      updatedAt: DateTime.now(),
    );
  }

  PaymentModel updateTransaction(String transId) {
    return copyWith(
      transactionId: transId,
      updatedAt: DateTime.now(),
    );
  }

  double calculateRemainingAmount() {
    return grandTotal - paidAmount;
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
    return 'PaymentModel(id: $id, order: $orderId, status: $paymentStatus, total: $grandTotal)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
