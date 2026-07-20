import 'dart:convert';
import 'package:flutter/material.dart';

// ====================================================
// CONSTANTS
// ====================================================

class NotificationConstants {
  // Notification Types
  static const String order = 'order';
  static const String payment = 'payment';
  static const String reward = 'reward';
  static const String coupon = 'coupon';
  static const String promotion = 'promotion';
  static const String announcement = 'announcement';
  static const String system = 'system';
  static const String chat = 'chat';

  // Priorities
  static const String high = 'high';
  static const String normal = 'normal';
  static const String low = 'low';

  // Channels
  static const String defaultChannel = 'kscos_notifications';
  static const String orderChannel = 'order_updates';
  static const String promoChannel = 'promotional';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a notification in the KSCOS system.
class NotificationModel {
  // Fields
  final String id;
  final String notificationId;
  final String userId;
  final String senderId;
  final String receiverId;
  final String orderId;
  final String paymentId;
  final String shopId;
  final String productId;
  final String categoryId;
  final String title;
  final String subtitle;
  final String message;
  final String shortMessage;
  final String image;
  final String icon;
  final String bannerImage;
  final String actionRoute;
  final String actionId;
  final String deepLink;
  final String notificationType;
  final String notificationCategory;
  final String priority;
  final String channel;
  final String sound;
  final String vibrationPattern;
  final String colorHex;
  final String groupKey;
  final String collapseKey;
  final String status;
  final bool isRead;
  final bool isSeen;
  final bool isPinned;
  final bool isImportant;
  final bool isSilent;
  final bool isPromotional;
  final bool isTransactional;
  final bool isSystem;
  final bool isCampusAnnouncement;
  final bool allowReply;
  final bool allowDismiss;
  final bool hasAction;
  final bool hasImage;
  final bool hasBanner;
  final bool hasSound;
  final bool hasVibration;
  final bool isScheduled;
  final bool isExpired;
  final bool isArchived;
  final int badgeCount;
  final Map<String, dynamic> payload;
  final Map<String, dynamic> metadata;
  final DateTime? scheduledAt;
  final DateTime sentAt;
  final DateTime? readAt;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Static Constants Accessors
  static const String typeOrder = NotificationConstants.order;
  static const String typePayment = NotificationConstants.payment;
  static const String typeReward = NotificationConstants.reward;
  static const String typeCoupon = NotificationConstants.coupon;
  static const String typePromotion = NotificationConstants.promotion;
  static const String typeAnnouncement = NotificationConstants.announcement;
  static const String typeSystem = NotificationConstants.system;
  static const String priorityHigh = NotificationConstants.high;
  static const String priorityNormal = NotificationConstants.normal;
  static const String priorityLow = NotificationConstants.low;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const NotificationModel({
    required this.id,
    required this.notificationId,
    required this.userId,
    required this.senderId,
    required this.receiverId,
    required this.orderId,
    required this.paymentId,
    required this.shopId,
    required this.productId,
    required this.categoryId,
    required this.title,
    required this.subtitle,
    required this.message,
    required this.shortMessage,
    required this.image,
    required this.icon,
    required this.bannerImage,
    required this.actionRoute,
    required this.actionId,
    required this.deepLink,
    required this.notificationType,
    required this.notificationCategory,
    required this.priority,
    required this.channel,
    required this.sound,
    required this.vibrationPattern,
    required this.colorHex,
    required this.groupKey,
    required this.collapseKey,
    required this.status,
    required this.isRead,
    required this.isSeen,
    required this.isPinned,
    required this.isImportant,
    required this.isSilent,
    required this.isPromotional,
    required this.isTransactional,
    required this.isSystem,
    required this.isCampusAnnouncement,
    required this.allowReply,
    required this.allowDismiss,
    required this.hasAction,
    required this.hasImage,
    required this.hasBanner,
    required this.hasSound,
    required this.hasVibration,
    required this.isScheduled,
    required this.isExpired,
    required this.isArchived,
    required this.badgeCount,
    required this.payload,
    required this.metadata,
    this.scheduledAt,
    required this.sentAt,
    this.readAt,
    this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.empty() {
    final now = DateTime.now();
    return NotificationModel(
      id: '',
      notificationId: '',
      userId: '',
      senderId: '',
      receiverId: '',
      orderId: '',
      paymentId: '',
      shopId: '',
      productId: '',
      categoryId: '',
      title: '',
      subtitle: '',
      message: '',
      shortMessage: '',
      image: '',
      icon: '',
      bannerImage: '',
      actionRoute: '',
      actionId: '',
      deepLink: '',
      notificationType: typeSystem,
      notificationCategory: 'general',
      priority: priorityNormal,
      channel: NotificationConstants.defaultChannel,
      sound: 'default',
      vibrationPattern: 'default',
      colorHex: '#6200EE',
      groupKey: '',
      collapseKey: '',
      status: 'delivered',
      isRead: false,
      isSeen: false,
      isPinned: false,
      isImportant: false,
      isSilent: false,
      isPromotional: false,
      isTransactional: true,
      isSystem: true,
      isCampusAnnouncement: false,
      allowReply: false,
      allowDismiss: true,
      hasAction: false,
      hasImage: false,
      hasBanner: false,
      hasSound: true,
      hasVibration: true,
      isScheduled: false,
      isExpired: false,
      isArchived: false,
      badgeCount: 0,
      payload: {},
      metadata: {},
      sentAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory NotificationModel.sample() {
    final now = DateTime.now();
    return NotificationModel.empty().copyWith(
      id: 'notif_123',
      title: 'Lunch is Ready!',
      message: 'Your order #ORD-445 is ready for pickup at the Cafe.',
      notificationType: typeOrder,
      isTransactional: true,
      isImportant: true,
      sentAt: now,
    );
  }

  factory NotificationModel.orderPlaced(String orderId) {
    return NotificationModel.empty().copyWith(
      title: 'Order Placed',
      message: 'Your order #$orderId has been successfully placed.',
      orderId: orderId,
      notificationType: typeOrder,
      isTransactional: true,
    );
  }

  factory NotificationModel.paymentSuccess(String paymentId, double amount) {
    return NotificationModel.empty().copyWith(
      title: 'Payment Successful',
      message: 'Payment of ₹$amount was successful. Transaction ID: $paymentId',
      paymentId: paymentId,
      notificationType: typePayment,
      isTransactional: true,
    );
  }

  factory NotificationModel.paymentFailed(String paymentId) {
    return NotificationModel.empty().copyWith(
      title: 'Payment Failed',
      message: 'Your payment for transaction $paymentId failed. Please try again.',
      paymentId: paymentId,
      notificationType: typePayment,
      priority: priorityHigh,
      isImportant: true,
    );
  }

  factory NotificationModel.orderReady(String orderId, String shopName) {
    return NotificationModel.empty().copyWith(
      title: 'Order Ready!',
      message: 'Your order from $shopName is ready for pickup.',
      orderId: orderId,
      shopId: shopName,
      notificationType: typeOrder,
      priority: priorityHigh,
      isImportant: true,
    );
  }

  factory NotificationModel.orderDelivered(String orderId) {
    return NotificationModel.empty().copyWith(
      title: 'Order Delivered',
      message: 'Order #$orderId has been delivered. Enjoy your meal!',
      orderId: orderId,
      notificationType: typeOrder,
    );
  }

  factory NotificationModel.rewardEarned(int points) {
    return NotificationModel.empty().copyWith(
      title: 'Rewards Earned!',
      message: 'Congratulations! You just earned $points KSCOS points.',
      notificationType: typeReward,
      isPromotional: true,
    );
  }

  factory NotificationModel.couponReceived(String code) {
    return NotificationModel.empty().copyWith(
      title: 'New Coupon!',
      message: 'You received a new discount coupon: $code. Use it on your next order.',
      notificationType: typeCoupon,
      isPromotional: true,
    );
  }

  factory NotificationModel.systemNotification(String title, String msg) {
    return NotificationModel.empty().copyWith(
      title: title,
      message: msg,
      notificationType: typeSystem,
      isSystem: true,
    );
  }

  factory NotificationModel.announcement(String title, String msg) {
    return NotificationModel.empty().copyWith(
      title: title,
      message: msg,
      notificationType: typeAnnouncement,
      isCampusAnnouncement: true,
      priority: priorityHigh,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  NotificationModel copyWith({
    String? id,
    String? notificationId,
    String? userId,
    String? senderId,
    String? receiverId,
    String? orderId,
    String? paymentId,
    String? shopId,
    String? productId,
    String? categoryId,
    String? title,
    String? subtitle,
    String? message,
    String? shortMessage,
    String? image,
    String? icon,
    String? bannerImage,
    String? actionRoute,
    String? actionId,
    String? deepLink,
    String? notificationType,
    String? notificationCategory,
    String? priority,
    String? channel,
    String? sound,
    String? vibrationPattern,
    String? colorHex,
    String? groupKey,
    String? collapseKey,
    String? status,
    bool? isRead,
    bool? isSeen,
    bool? isPinned,
    bool? isImportant,
    bool? isSilent,
    bool? isPromotional,
    bool? isTransactional,
    bool? isSystem,
    bool? isCampusAnnouncement,
    bool? allowReply,
    bool? allowDismiss,
    bool? hasAction,
    bool? hasImage,
    bool? hasBanner,
    bool? hasSound,
    bool? hasVibration,
    bool? isScheduled,
    bool? isExpired,
    bool? isArchived,
    int? badgeCount,
    Map<String, dynamic>? payload,
    Map<String, dynamic>? metadata,
    DateTime? scheduledAt,
    DateTime? sentAt,
    DateTime? readAt,
    DateTime? expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      orderId: orderId ?? this.orderId,
      paymentId: paymentId ?? this.paymentId,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      message: message ?? this.message,
      shortMessage: shortMessage ?? this.shortMessage,
      image: image ?? this.image,
      icon: icon ?? this.icon,
      bannerImage: bannerImage ?? this.bannerImage,
      actionRoute: actionRoute ?? this.actionRoute,
      actionId: actionId ?? this.actionId,
      deepLink: deepLink ?? this.deepLink,
      notificationType: notificationType ?? this.notificationType,
      notificationCategory: notificationCategory ?? this.notificationCategory,
      priority: priority ?? this.priority,
      channel: channel ?? this.channel,
      sound: sound ?? this.sound,
      vibrationPattern: vibrationPattern ?? this.vibrationPattern,
      colorHex: colorHex ?? this.colorHex,
      groupKey: groupKey ?? this.groupKey,
      collapseKey: collapseKey ?? this.collapseKey,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
      isSeen: isSeen ?? this.isSeen,
      isPinned: isPinned ?? this.isPinned,
      isImportant: isImportant ?? this.isImportant,
      isSilent: isSilent ?? this.isSilent,
      isPromotional: isPromotional ?? this.isPromotional,
      isTransactional: isTransactional ?? this.isTransactional,
      isSystem: isSystem ?? this.isSystem,
      isCampusAnnouncement: isCampusAnnouncement ?? this.isCampusAnnouncement,
      allowReply: allowReply ?? this.allowReply,
      allowDismiss: allowDismiss ?? this.allowDismiss,
      hasAction: hasAction ?? this.hasAction,
      hasImage: hasImage ?? this.hasImage,
      hasBanner: hasBanner ?? this.hasBanner,
      hasSound: hasSound ?? this.hasSound,
      hasVibration: hasVibration ?? this.hasVibration,
      isScheduled: isScheduled ?? this.isScheduled,
      isExpired: isExpired ?? this.isExpired,
      isArchived: isArchived ?? this.isArchived,
      badgeCount: badgeCount ?? this.badgeCount,
      payload: payload ?? this.payload,
      metadata: metadata ?? this.metadata,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      sentAt: sentAt ?? this.sentAt,
      readAt: readAt ?? this.readAt,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'notificationId': notificationId,
      'userId': userId,
      'senderId': senderId,
      'receiverId': receiverId,
      'orderId': orderId,
      'paymentId': paymentId,
      'shopId': shopId,
      'productId': productId,
      'categoryId': categoryId,
      'title': title,
      'subtitle': subtitle,
      'message': message,
      'shortMessage': shortMessage,
      'image': image,
      'icon': icon,
      'bannerImage': bannerImage,
      'actionRoute': actionRoute,
      'actionId': actionId,
      'deepLink': deepLink,
      'notificationType': notificationType,
      'notificationCategory': notificationCategory,
      'priority': priority,
      'channel': channel,
      'sound': sound,
      'vibrationPattern': vibrationPattern,
      'colorHex': colorHex,
      'groupKey': groupKey,
      'collapseKey': collapseKey,
      'status': status,
      'isRead': isRead,
      'isSeen': isSeen,
      'isPinned': isPinned,
      'isImportant': isImportant,
      'isSilent': isSilent,
      'isPromotional': isPromotional,
      'isTransactional': isTransactional,
      'isSystem': isSystem,
      'isCampusAnnouncement': isCampusAnnouncement,
      'allowReply': allowReply,
      'allowDismiss': allowDismiss,
      'hasAction': hasAction,
      'hasImage': hasImage,
      'hasBanner': hasBanner,
      'hasSound': hasSound,
      'hasVibration': hasVibration,
      'isScheduled': isScheduled,
      'isExpired': isExpired,
      'isArchived': isArchived,
      'badgeCount': badgeCount,
      'payload': payload,
      'metadata': metadata,
      'scheduledAt': scheduledAt?.toIso8601String(),
      'sentAt': sentAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      notificationId: map['notificationId'] ?? '',
      userId: map['userId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      orderId: map['orderId'] ?? '',
      paymentId: map['paymentId'] ?? '',
      shopId: map['shopId'] ?? '',
      productId: map['productId'] ?? '',
      categoryId: map['categoryId'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      message: map['message'] ?? '',
      shortMessage: map['shortMessage'] ?? '',
      image: map['image'] ?? '',
      icon: map['icon'] ?? '',
      bannerImage: map['bannerImage'] ?? '',
      actionRoute: map['actionRoute'] ?? '',
      actionId: map['actionId'] ?? '',
      deepLink: map['deepLink'] ?? '',
      notificationType: map['notificationType'] ?? typeSystem,
      notificationCategory: map['notificationCategory'] ?? 'general',
      priority: map['priority'] ?? priorityNormal,
      channel: map['channel'] ?? NotificationConstants.defaultChannel,
      sound: map['sound'] ?? 'default',
      vibrationPattern: map['vibrationPattern'] ?? 'default',
      colorHex: map['colorHex'] ?? '#6200EE',
      groupKey: map['groupKey'] ?? '',
      collapseKey: map['collapseKey'] ?? '',
      status: map['status'] ?? 'delivered',
      isRead: map['isRead'] ?? false,
      isSeen: map['isSeen'] ?? false,
      isPinned: map['isPinned'] ?? false,
      isImportant: map['isImportant'] ?? false,
      isSilent: map['isSilent'] ?? false,
      isPromotional: map['isPromotional'] ?? false,
      isTransactional: map['isTransactional'] ?? true,
      isSystem: map['isSystem'] ?? true,
      isCampusAnnouncement: map['isCampusAnnouncement'] ?? false,
      allowReply: map['allowReply'] ?? false,
      allowDismiss: map['allowDismiss'] ?? true,
      hasAction: map['hasAction'] ?? false,
      hasImage: map['hasImage'] ?? false,
      hasBanner: map['hasBanner'] ?? false,
      hasSound: map['hasSound'] ?? true,
      hasVibration: map['hasVibration'] ?? true,
      isScheduled: map['isScheduled'] ?? false,
      isExpired: map['isExpired'] ?? false,
      isArchived: map['isArchived'] ?? false,
      badgeCount: map['badgeCount'] ?? 0,
      payload: Map<String, dynamic>.from(map['payload'] ?? {}),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      scheduledAt: map['scheduledAt'] != null ? DateTime.parse(map['scheduledAt']) : null,
      sentAt: map['sentAt'] != null ? DateTime.parse(map['sentAt']) : DateTime.now(),
      readAt: map['readAt'] != null ? DateTime.parse(map['readAt']) : null,
      expiresAt: map['expiresAt'] != null ? DateTime.parse(map['expiresAt']) : null,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory NotificationModel.fromJson(String source) => NotificationModel.fromMap(json.decode(source));

  // ====================================================
  // FIRESTORE
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static NotificationModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return NotificationModel.fromMap(map);
  }

  // Helper Getters
  Color get color {
    try {
      if (colorHex.isEmpty) return const Color(0xFF6200EE);
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF6200EE);
    }
  }

  IconData get iconData {
    switch (notificationType) {
      case NotificationConstants.order:
        return Icons.shopping_bag_rounded;
      case NotificationConstants.payment:
        return Icons.account_balance_wallet_rounded;
      case NotificationConstants.reward:
        return Icons.stars_rounded;
      case NotificationConstants.coupon:
        return Icons.local_offer_rounded;
      case NotificationConstants.promotion:
        return Icons.campaign_rounded;
      case NotificationConstants.announcement:
        return Icons.announcement_rounded;
      case NotificationConstants.system:
        return Icons.settings_suggest_rounded;
      case NotificationConstants.chat:
        return Icons.chat_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  String get displayTitle => title.isNotEmpty ? title : 'Notification';
  String get displaySubtitle => subtitle.isNotEmpty ? subtitle : (shortMessage.isNotEmpty ? shortMessage : '');
  String get displayMessage => message;
  String get displayCategory => notificationCategory.toUpperCase();
  String get displayPriority => priority.toUpperCase();
  String get displayStatus => status.toUpperCase();

  String get formattedCreatedDate => '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  String get formattedReadDate => readAt != null ? '${readAt!.day}/${readAt!.month}/${readAt!.year}' : 'Unread';
  String get formattedScheduledDate => scheduledAt != null ? '${scheduledAt!.day}/${scheduledAt!.month}/${scheduledAt!.year}' : 'N/A';
  String get formattedExpiryDate => expiresAt != null ? '${expiresAt!.day}/${expiresAt!.month}/${expiresAt!.year}' : 'Never';

  // boolean helper getters (Note: hasImage is also a field in prompt, but I should use fields where possible)
  // Re-checking prompt: fields include bool hasImage, bool hasBanner, bool hasAction, etc.
  
  bool get hasPayload => payload.isNotEmpty;
  bool get hasExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  bool get isUnread => !isRead;
  bool get isHighPriority => priority == priorityHigh;
  bool get isNormalPriority => priority == priorityNormal;
  bool get isLowPriority => priority == priorityLow;

  bool get isOrderNotification => notificationType == typeOrder;
  bool get isPaymentNotification => notificationType == typePayment;
  bool get isRewardNotification => notificationType == typeReward;
  bool get isCouponNotification => notificationType == typeCoupon;
  bool get isPromotionNotification => notificationType == typePromotion;
  bool get isAnnouncement => notificationType == typeAnnouncement || isCampusAnnouncement;

  bool get canOpen => actionRoute.isNotEmpty || deepLink.isNotEmpty || hasAction;
  bool get canDismiss => allowDismiss;
  bool get canReply => allowReply;
  bool get canArchive => !isArchived;

  String get notificationAge {
    final diff = DateTime.now().difference(sentAt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  // ====================================================
  // VALIDATION
  // ====================================================

  bool get hasValidTitle => title.isNotEmpty;
  bool get hasValidMessage => message.isNotEmpty;
  bool get hasValidReceiver => receiverId.isNotEmpty || userId.isNotEmpty;
  bool get hasValidPayload => payload.isNotEmpty || orderId.isNotEmpty || paymentId.isNotEmpty;
  bool get hasValidRoute => actionRoute.isNotEmpty || deepLink.isNotEmpty;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  NotificationModel markAsRead() {
    final now = DateTime.now();
    return copyWith(
      isRead: true,
      readAt: now,
      updatedAt: now,
    );
  }

  NotificationModel markAsUnread() {
    return copyWith(
      isRead: false,
      readAt: null,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel markAsSeen() {
    return copyWith(
      isSeen: true,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel markAsPinned() {
    return copyWith(
      isPinned: true,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel unpin() {
    return copyWith(
      isPinned: false,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel archive() {
    return copyWith(
      isArchived: true,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel restore() {
    return copyWith(
      isArchived: false,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel expire() {
    return copyWith(
      isExpired: true,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel schedule(DateTime time) {
    return copyWith(
      scheduledAt: time,
      isScheduled: true,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel cancelSchedule() {
    return copyWith(
      scheduledAt: null,
      isScheduled: false,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel incrementBadge() {
    return copyWith(
      badgeCount: badgeCount + 1,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel clearBadge() {
    return copyWith(
      badgeCount: 0,
      updatedAt: DateTime.now(),
    );
  }

  NotificationModel updatePayload(Map<String, dynamic> newPayload) {
    return copyWith(
      payload: newPayload,
      updatedAt: DateTime.now(),
    );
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
    return 'NotificationModel(id: $id, title: $title, type: $notificationType, read: $isRead)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
