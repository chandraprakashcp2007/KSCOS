import 'order.dart';
import 'user_role.dart';

export 'order.dart' show RefundStatus;

class OrderTransitionDecision {
  final bool allowed;
  final String reason;

  const OrderTransitionDecision._(this.allowed, this.reason);

  const OrderTransitionDecision.allow() : this._(true, 'Transition is valid.');

  const OrderTransitionDecision.deny(String reason) : this._(false, reason);
}

/// Client-side workflow guard for clear UI feedback. Server RPC checks remain
/// authoritative for every persisted transition.
class OrderTransitionPolicy {
  const OrderTransitionPolicy._();

  static OrderTransitionDecision evaluate({
    required Order order,
    required OrderStatus nextStatus,
    required UserRole actorRole,
    required String actorId,
    required String? assignedShopId,
    bool pickupRedeemed = false,
    bool deliveryConfirmed = false,
  }) {
    if (actorId.isEmpty) {
      return const OrderTransitionDecision.deny(
        'Sign in before updating an order.',
      );
    }

    if (actorRole == UserRole.student) {
      if (order.studentId != actorId) {
        return const OrderTransitionDecision.deny(
          'Students can only update their own orders.',
        );
      }
      if (order.status == OrderStatus.pendingAcceptance &&
          nextStatus == OrderStatus.cancelled) {
        return const OrderTransitionDecision.allow();
      }
      return const OrderTransitionDecision.deny(
        'Students can only cancel an order while it is awaiting shop response.',
      );
    }

    if (actorRole == UserRole.shopOwner || actorRole == UserRole.shopEmployee) {
      if (assignedShopId != order.shopId) {
        return const OrderTransitionDecision.deny(
          'This order belongs to another shop.',
        );
      }
      final validShopTransition =
          (order.status == OrderStatus.accepted &&
              nextStatus == OrderStatus.preparing) ||
          (order.status == OrderStatus.preparing &&
              nextStatus == OrderStatus.readyForPickup);
      if (validShopTransition) return const OrderTransitionDecision.allow();
      if (order.status == OrderStatus.readyForPickup &&
          nextStatus == OrderStatus.completed &&
          pickupRedeemed) {
        return const OrderTransitionDecision.allow();
      }
      return const OrderTransitionDecision.deny(
        'The requested shop order transition is not allowed.',
      );
    }

    if (actorRole == UserRole.deliveryPartner) {
      if (order.deliveryPartnerId != actorId) {
        return const OrderTransitionDecision.deny(
          'This order is not assigned to this delivery partner.',
        );
      }
      if (order.status == OrderStatus.outForDelivery &&
          nextStatus == OrderStatus.completed &&
          deliveryConfirmed) {
        return const OrderTransitionDecision.allow();
      }
      return const OrderTransitionDecision.deny(
        'Delivery completion requires verified delivery confirmation.',
      );
    }

    if (actorRole == UserRole.admin) {
      if (order.status == OrderStatus.readyForPickup &&
          nextStatus == OrderStatus.completed &&
          pickupRedeemed) {
        return const OrderTransitionDecision.allow();
      }
      return const OrderTransitionDecision.deny(
        'Administrator changes must use a supported audited action.',
      );
    }

    return const OrderTransitionDecision.deny(
      'This role cannot update orders.',
    );
  }
}

enum DeliveryAssignmentStatus {
  offered,
  accepted,
  rejected,
  pickedUp,
  delivered,
  cancelled,
}

extension DeliveryAssignmentStatusPresentation on DeliveryAssignmentStatus {
  String get label => switch (this) {
    DeliveryAssignmentStatus.offered => 'Offered',
    DeliveryAssignmentStatus.accepted => 'Accepted',
    DeliveryAssignmentStatus.rejected => 'Declined',
    DeliveryAssignmentStatus.pickedUp => 'Picked up',
    DeliveryAssignmentStatus.delivered => 'Delivered',
    DeliveryAssignmentStatus.cancelled => 'Cancelled',
  };
}

bool isValidDeliveryConfirmationCode(String value) =>
    RegExp(r'^[0-9]{6}$').hasMatch(value);

class DeliveryAssignmentEvent {
  final String action;
  final String actorId;
  final DateTime occurredAt;
  final String? reason;

  const DeliveryAssignmentEvent({
    required this.action,
    required this.actorId,
    required this.occurredAt,
    this.reason,
  });

  Map<String, Object?> toMap() => {
    'action': action,
    'actor_id': actorId,
    'occurred_at': occurredAt.toUtc().toIso8601String(),
    'reason': reason,
  };

  factory DeliveryAssignmentEvent.fromMap(Map<String, dynamic> map) {
    final action = map['action'];
    final actorId = map['actor_id'];
    final timestamp = DateTime.tryParse(
      (map['occurred_at'] ?? map['created_at']) as String? ?? '',
    );
    if (action is! String ||
        action.isEmpty ||
        actorId is! String ||
        timestamp == null) {
      throw const FormatException('Invalid delivery assignment event.');
    }
    return DeliveryAssignmentEvent(
      action: action,
      actorId: actorId,
      occurredAt: timestamp.toLocal(),
      reason: map['reason'] as String?,
    );
  }
}

class DeliveryAssignment {
  final String id;
  final String orderId;
  final String shopId;
  final String studentId;
  final String? partnerId;
  final DeliveryAssignmentStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final List<DeliveryAssignmentEvent> history;

  const DeliveryAssignment({
    required this.id,
    required this.orderId,
    required this.shopId,
    required this.studentId,
    required this.partnerId,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.history = const [],
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'order_id': orderId,
    'shop_id': shopId,
    'student_id': studentId,
    'partner_id': partnerId,
    'status': status.name,
    'created_at': createdAt.toUtc().toIso8601String(),
    'accepted_at': acceptedAt?.toUtc().toIso8601String(),
    'picked_up_at': pickedUpAt?.toUtc().toIso8601String(),
    'delivered_at': deliveredAt?.toUtc().toIso8601String(),
    'history': history.map((event) => event.toMap()).toList(growable: false),
  };

  factory DeliveryAssignment.fromMap(Map<String, dynamic> map) {
    DateTime? parseDate(String key) {
      final value = map[key];
      if (value == null) return null;
      if (value is! String) throw FormatException('Invalid $key.');
      final parsed = DateTime.tryParse(value);
      if (parsed == null) throw FormatException('Invalid $key.');
      return parsed.toLocal();
    }

    final id = map['id'];
    final orderId = map['order_id'];
    final shopId = map['shop_id'];
    final studentId = map['student_id'];
    final partnerId = map['partner_id'];
    final statusName = map['status'];
    final createdAt = parseDate('created_at');
    if ([
          id,
          orderId,
          shopId,
          studentId,
        ].any((value) => value is! String || value.isEmpty) ||
        (partnerId != null && partnerId is! String) ||
        statusName is! String ||
        createdAt == null) {
      throw const FormatException('Invalid delivery assignment record.');
    }
    final status = DeliveryAssignmentStatus.values
        .where((value) => value.name == statusName)
        .firstOrNull;
    if (status == null) {
      throw FormatException('Unsupported assignment status: $statusName');
    }
    final historyRows = map['history'] as List<dynamic>? ?? const [];
    return DeliveryAssignment(
      id: id as String,
      orderId: orderId as String,
      shopId: shopId as String,
      studentId: studentId as String,
      partnerId: partnerId as String?,
      status: status,
      createdAt: createdAt,
      acceptedAt: parseDate('accepted_at'),
      pickedUpAt: parseDate('picked_up_at'),
      deliveredAt: parseDate('delivered_at'),
      history: historyRows
          .map(
            (row) => DeliveryAssignmentEvent.fromMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false),
    );
  }

  DeliveryAssignment copyWith({
    String? partnerId,
    bool clearPartner = false,
    DeliveryAssignmentStatus? status,
    DateTime? acceptedAt,
    bool clearAcceptedAt = false,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    List<DeliveryAssignmentEvent>? history,
  }) => DeliveryAssignment(
    id: id,
    orderId: orderId,
    shopId: shopId,
    studentId: studentId,
    partnerId: clearPartner ? null : partnerId ?? this.partnerId,
    status: status ?? this.status,
    createdAt: createdAt,
    acceptedAt: clearAcceptedAt ? null : acceptedAt ?? this.acceptedAt,
    pickedUpAt: pickedUpAt ?? this.pickedUpAt,
    deliveredAt: deliveredAt ?? this.deliveredAt,
    history: history ?? this.history,
  );

  bool canTransitionTo(
    DeliveryAssignmentStatus next, {
    required String actorId,
  }) {
    if (actorId.isEmpty || partnerId != actorId) return false;
    return switch ((status, next)) {
      (DeliveryAssignmentStatus.offered, DeliveryAssignmentStatus.accepted) =>
        true,
      (DeliveryAssignmentStatus.offered, DeliveryAssignmentStatus.rejected) =>
        true,
      (DeliveryAssignmentStatus.accepted, DeliveryAssignmentStatus.pickedUp) =>
        true,
      (DeliveryAssignmentStatus.pickedUp, DeliveryAssignmentStatus.delivered) =>
        true,
      _ => false,
    };
  }
}

class OrderRefundState {
  final RefundStatus status;
  final double amount;
  final String? providerReference;

  const OrderRefundState({
    required this.status,
    required this.amount,
    this.providerReference,
  });

  bool get isValid =>
      amount.isFinite &&
      amount >= 0 &&
      (status != RefundStatus.notApplicable || amount == 0);
}
