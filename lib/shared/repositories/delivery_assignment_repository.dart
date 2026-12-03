import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/order.dart';
import '../models/order_workflow.dart';

class DeliveryPartner {
  final String id;
  final String displayName;
  final bool isApproved;
  final bool isAvailable;
  final Set<String> eligibleShopIds;

  const DeliveryPartner({
    required this.id,
    required this.displayName,
    required this.isApproved,
    required this.isAvailable,
    this.eligibleShopIds = const {},
  });

  DeliveryPartner copyWith({bool? isAvailable}) => DeliveryPartner(
    id: id,
    displayName: displayName,
    isApproved: isApproved,
    isAvailable: isAvailable ?? this.isAvailable,
    eligibleShopIds: eligibleShopIds,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'display_name': displayName,
    'is_approved': isApproved,
    'is_available': isAvailable,
    'eligible_shop_ids': eligibleShopIds.toList(growable: false),
  };

  factory DeliveryPartner.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final name = map['display_name'] ?? map['full_name'];
    final approved = map['is_approved'];
    final available = map['is_available'];
    if (id is! String ||
        id.isEmpty ||
        name is! String ||
        approved is! bool ||
        available is! bool) {
      throw const FormatException('Invalid delivery partner record.');
    }
    return DeliveryPartner(
      id: id,
      displayName: name,
      isApproved: approved,
      isAvailable: available,
      eligibleShopIds: Set<String>.from(
        map['eligible_shop_ids'] as List? ?? const [],
      ),
    );
  }
}

abstract interface class DeliveryAssignmentRepository {
  Future<DeliveryPartner> getPartnerProfile(String partnerId);
  Future<List<DeliveryAssignment>> listAvailableJobs(String partnerId);
  Future<List<DeliveryAssignment>> listForPartner(String partnerId);
  Future<DeliveryAssignment?> findForStudentOrder({
    required String studentId,
    required String orderId,
  });
  Future<List<DeliveryAssignment>> listForShop({
    required String shopId,
    required String actorId,
  });
  Future<DeliveryPartner> setAvailability({
    required String partnerId,
    required bool available,
  });
  Future<DeliveryAssignment> createOffer({
    required Order order,
    required String actorId,
    required String assignedShopId,
  });
  Future<DeliveryAssignment> accept({
    required String assignmentId,
    required String partnerId,
  });
  Future<DeliveryAssignment> reject({
    required String assignmentId,
    required String partnerId,
    required String reason,
  });
  Future<DeliveryAssignment> confirmPickup({
    required String assignmentId,
    required String partnerId,
  });
  Future<DeliveryAssignment> confirmDelivery({
    required String assignmentId,
    required String partnerId,
    required String confirmationCode,
  });
  Future<DeliveryAssignment> reassign({
    required String assignmentId,
    required String actorId,
    required String assignedShopId,
  });
  Future<DeliveryAssignment> cancel({
    required String assignmentId,
    required String actorId,
    required String assignedShopId,
  });
}

/// Deterministic in-memory implementation for tests and explicitly local demos.
/// It must not be used as evidence of a server assignment or delivery.
class LocalDeliveryAssignmentRepository
    implements DeliveryAssignmentRepository {
  LocalDeliveryAssignmentRepository({
    required Iterable<DeliveryPartner> partners,
    DateTime Function()? clock,
    String Function()? idGenerator,
    String Function()? deliveryCodeGenerator,
  }) : _partners = {for (final partner in partners) partner.id: partner},
       _clock = clock ?? DateTime.now,
       _idGenerator = idGenerator ?? _defaultId,
       _deliveryCodeGenerator = deliveryCodeGenerator ?? _defaultCode;

  static int _localSequence = 0;
  static String _defaultId() => 'local-delivery-${_localSequence++}';
  static String _defaultCode() => '246810';

  final Map<String, DeliveryPartner> _partners;
  final Map<String, DeliveryAssignment> _assignments = {};
  final Map<String, String> _deliveryCodes = {};
  final Map<String, Set<String>> _ignoredByPartner = {};
  final DateTime Function() _clock;
  final String Function() _idGenerator;
  final String Function() _deliveryCodeGenerator;

  @override
  Future<DeliveryPartner> getPartnerProfile(String partnerId) async =>
      _requireEligiblePartner(partnerId);

  @override
  Future<List<DeliveryAssignment>> listAvailableJobs(String partnerId) async {
    final partner = _requireEligiblePartner(partnerId);
    if (!partner.isAvailable) return const [];
    return _assignments.values
        .where(
          (assignment) =>
              assignment.status == DeliveryAssignmentStatus.offered &&
              assignment.partnerId == null &&
              (partner.eligibleShopIds.isEmpty ||
                  partner.eligibleShopIds.contains(assignment.shopId)) &&
              !(_ignoredByPartner[partnerId]?.contains(assignment.id) ?? false),
        )
        .toList(growable: false);
  }

  @override
  Future<List<DeliveryAssignment>> listForPartner(String partnerId) async =>
      _assignments.values
          .where((assignment) => assignment.partnerId == partnerId)
          .toList(growable: false);

  @override
  Future<DeliveryAssignment?> findForStudentOrder({
    required String studentId,
    required String orderId,
  }) async {
    for (final assignment in _assignments.values) {
      if (assignment.studentId == studentId && assignment.orderId == orderId) {
        return assignment;
      }
    }
    return null;
  }

  @override
  Future<List<DeliveryAssignment>> listForShop({
    required String shopId,
    required String actorId,
  }) async {
    if (!_isShopOwner(actorId, shopId)) {
      throw StateError(
        'This account cannot view another shop’s delivery assignments.',
      );
    }
    return _assignments.values
        .where((assignment) => assignment.shopId == shopId)
        .toList(growable: false);
  }

  @override
  Future<DeliveryPartner> setAvailability({
    required String partnerId,
    required bool available,
  }) async {
    final partner = _requireEligiblePartner(partnerId);
    final updated = partner.copyWith(isAvailable: available);
    _partners[partnerId] = updated;
    return updated;
  }

  @override
  Future<DeliveryAssignment> createOffer({
    required Order order,
    required String actorId,
    required String assignedShopId,
  }) async {
    if (!_isShopOwner(actorId, assignedShopId) ||
        assignedShopId != order.shopId) {
      throw StateError(
        'Only the assigned shop can offer delivery for this order.',
      );
    }
    if (!order.isDelivery || order.status != OrderStatus.readyForPickup) {
      throw StateError('Only a ready, delivery-enabled order can be offered.');
    }
    final existing = _assignmentForOrder(order.id);
    if (existing != null &&
        existing.status != DeliveryAssignmentStatus.cancelled &&
        existing.status != DeliveryAssignmentStatus.rejected) {
      throw StateError('This order already has an active delivery assignment.');
    }
    if (existing != null) {
      final now = _clock();
      final reopened = existing.copyWith(
        clearPartner: true,
        clearAcceptedAt: true,
        status: DeliveryAssignmentStatus.offered,
        history: [...existing.history, _event('reoffered', actorId, now)],
      );
      _deliveryCodes[existing.id] = _deliveryCodeGenerator();
      for (final ignoredIds in _ignoredByPartner.values) {
        ignoredIds.remove(existing.id);
      }
      _assignments[existing.id] = reopened;
      return reopened;
    }
    final id = _idGenerator();
    if (id.trim().isEmpty || _assignments.containsKey(id)) {
      throw StateError('Assignment identifier must be unique.');
    }
    final now = _clock();
    final assignment = DeliveryAssignment(
      id: id,
      orderId: order.id,
      shopId: order.shopId,
      studentId: order.studentId,
      partnerId: null,
      status: DeliveryAssignmentStatus.offered,
      createdAt: now,
      history: [
        DeliveryAssignmentEvent(
          action: 'offered',
          actorId: actorId,
          occurredAt: now,
        ),
      ],
    );
    _assignments[id] = assignment;
    _deliveryCodes[id] = _deliveryCodeGenerator();
    return assignment;
  }

  @override
  Future<DeliveryAssignment> accept({
    required String assignmentId,
    required String partnerId,
  }) async {
    final partner = _requireEligiblePartner(partnerId);
    if (!partner.isAvailable) {
      throw StateError('Set yourself available before accepting a job.');
    }
    final assignment = _requireAssignment(assignmentId);
    if (partner.eligibleShopIds.isNotEmpty &&
        !partner.eligibleShopIds.contains(assignment.shopId)) {
      throw StateError(
        'This job is outside your assigned campus service area.',
      );
    }
    if (assignment.status != DeliveryAssignmentStatus.offered ||
        assignment.partnerId != null ||
        (_ignoredByPartner[partnerId]?.contains(assignmentId) ?? false)) {
      throw StateError('This delivery job is no longer available.');
    }
    final now = _clock();
    final updated = assignment.copyWith(
      partnerId: partnerId,
      status: DeliveryAssignmentStatus.accepted,
      acceptedAt: now,
      history: [...assignment.history, _event('accepted', partnerId, now)],
    );
    _assignments[assignmentId] = updated;
    return updated;
  }

  @override
  Future<DeliveryAssignment> reject({
    required String assignmentId,
    required String partnerId,
    required String reason,
  }) async {
    _requireEligiblePartner(partnerId);
    final assignment = _requireAssignment(assignmentId);
    final now = _clock();
    if (assignment.status == DeliveryAssignmentStatus.offered &&
        assignment.partnerId == null) {
      (_ignoredByPartner[partnerId] ??= <String>{}).add(assignmentId);
      final updated = assignment.copyWith(
        history: [
          ...assignment.history,
          _event('declined', partnerId, now, reason),
        ],
      );
      _assignments[assignmentId] = updated;
      return updated;
    }
    if (assignment.partnerId != partnerId ||
        assignment.status != DeliveryAssignmentStatus.accepted) {
      throw StateError('Only your accepted job can be released before pickup.');
    }
    final updated = assignment.copyWith(
      clearPartner: true,
      clearAcceptedAt: true,
      status: DeliveryAssignmentStatus.offered,
      history: [
        ...assignment.history,
        _event('released', partnerId, now, reason),
      ],
    );
    _assignments[assignmentId] = updated;
    return updated;
  }

  @override
  Future<DeliveryAssignment> confirmPickup({
    required String assignmentId,
    required String partnerId,
  }) async {
    final assignment = _requireAssignment(assignmentId);
    if (assignment.partnerId != partnerId ||
        !assignment.canTransitionTo(
          DeliveryAssignmentStatus.pickedUp,
          actorId: partnerId,
        )) {
      throw StateError(
        'Only the assigned partner can confirm pickup after accepting the job.',
      );
    }
    final now = _clock();
    final updated = assignment.copyWith(
      status: DeliveryAssignmentStatus.pickedUp,
      pickedUpAt: now,
      history: [...assignment.history, _event('picked_up', partnerId, now)],
    );
    _assignments[assignmentId] = updated;
    return updated;
  }

  @override
  Future<DeliveryAssignment> confirmDelivery({
    required String assignmentId,
    required String partnerId,
    required String confirmationCode,
  }) async {
    final assignment = _requireAssignment(assignmentId);
    if (assignment.partnerId != partnerId ||
        assignment.status != DeliveryAssignmentStatus.pickedUp ||
        confirmationCode != _deliveryCodes[assignmentId]) {
      throw StateError('Delivery confirmation is invalid for this assignment.');
    }
    final now = _clock();
    final updated = assignment.copyWith(
      status: DeliveryAssignmentStatus.delivered,
      deliveredAt: now,
      history: [...assignment.history, _event('delivered', partnerId, now)],
    );
    _assignments[assignmentId] = updated;
    return updated;
  }

  @override
  Future<DeliveryAssignment> reassign({
    required String assignmentId,
    required String actorId,
    required String assignedShopId,
  }) async {
    if (!_isShopOwner(actorId, assignedShopId)) {
      throw StateError('Only the assigned shop can reassign this delivery.');
    }
    final assignment = _requireAssignment(assignmentId);
    if (assignment.shopId != assignedShopId ||
        assignment.status == DeliveryAssignmentStatus.pickedUp ||
        assignment.status == DeliveryAssignmentStatus.delivered) {
      throw StateError('This delivery can no longer be reassigned.');
    }
    final now = _clock();
    final updated = assignment.copyWith(
      clearPartner: true,
      clearAcceptedAt: true,
      status: DeliveryAssignmentStatus.offered,
      history: [...assignment.history, _event('reassigned', actorId, now)],
    );
    for (final ignoredIds in _ignoredByPartner.values) {
      ignoredIds.remove(assignment.id);
    }
    _assignments[assignmentId] = updated;
    return updated;
  }

  @override
  Future<DeliveryAssignment> cancel({
    required String assignmentId,
    required String actorId,
    required String assignedShopId,
  }) async {
    if (!_isShopOwner(actorId, assignedShopId)) {
      throw StateError('Only the assigned shop can cancel this delivery.');
    }
    final assignment = _requireAssignment(assignmentId);
    if (assignment.shopId != assignedShopId ||
        assignment.status == DeliveryAssignmentStatus.pickedUp ||
        assignment.status == DeliveryAssignmentStatus.delivered) {
      throw StateError('Delivery cannot be cancelled after pickup.');
    }
    final now = _clock();
    _deliveryCodes.remove(assignmentId);
    final updated = assignment.copyWith(
      clearPartner: true,
      clearAcceptedAt: true,
      status: DeliveryAssignmentStatus.cancelled,
      history: [...assignment.history, _event('cancelled', actorId, now)],
    );
    _assignments[assignmentId] = updated;
    return updated;
  }

  DeliveryPartner _requireEligiblePartner(String partnerId) {
    final partner = _partners[partnerId];
    if (partner == null || !partner.isApproved) {
      throw StateError('An approved delivery partner account is required.');
    }
    return partner;
  }

  DeliveryAssignment _requireAssignment(String id) {
    final assignment = _assignments[id];
    if (assignment == null) {
      throw StateError('Delivery assignment was not found.');
    }
    return assignment;
  }

  DeliveryAssignment? _assignmentForOrder(String orderId) {
    for (final assignment in _assignments.values) {
      if (assignment.orderId == orderId) return assignment;
    }
    return null;
  }

  bool _isShopOwner(String actorId, String shopId) =>
      actorId.isNotEmpty && _shopOwners[actorId] == shopId;

  final Map<String, String> _shopOwners = {};

  /// Grants local test/demo shop scope. Production authorization is server-owned.
  void setLocalShopOwner(String actorId, String shopId) {
    if (actorId.isEmpty || shopId.isEmpty) {
      throw ArgumentError('Shop owner and shop are required.');
    }
    _shopOwners[actorId] = shopId;
  }

  DeliveryAssignmentEvent _event(
    String action,
    String actorId,
    DateTime at, [
    String? reason,
  ]) => DeliveryAssignmentEvent(
    action: action,
    actorId: actorId,
    occurredAt: at,
    reason: reason,
  );
}

/// Supabase adapter. All mutations use narrowly scoped RPCs; client-side role
/// checks are convenience only and are not a substitute for database checks.
class SupabaseDeliveryAssignmentRepository
    implements DeliveryAssignmentRepository {
  SupabaseDeliveryAssignmentRepository(this._client);

  final SupabaseClient _client;

  Future<dynamic> _rpc(String function, Map<String, Object?> parameters) =>
      _client.rpc(function, params: parameters);

  Future<DeliveryAssignment> _hydrate(dynamic response) async {
    if (response is! Map || response['id'] is! String) {
      throw const FormatException('Invalid assignment response.');
    }
    final row = await _client
        .from('delivery_assignments')
        .select('*, delivery_assignment_events(*)')
        .eq('id', response['id'] as String)
        .single();
    final map = Map<String, dynamic>.from(row);
    map['history'] = map.remove('delivery_assignment_events');
    return DeliveryAssignment.fromMap(map);
  }

  Future<List<DeliveryAssignment>> _hydrateRows(dynamic rows) async {
    if (rows is! List) {
      throw const FormatException('Invalid delivery assignment response.');
    }
    return Future.wait(rows.map(_hydrate));
  }

  @override
  Future<DeliveryPartner> getPartnerProfile(String partnerId) async {
    final row = await _client
        .from('profiles')
        .select('id, full_name, delivery_is_approved, delivery_is_available')
        .eq('id', partnerId)
        .single();
    return DeliveryPartner.fromMap({
      'id': row['id'],
      'display_name': row['full_name'],
      'is_approved': row['delivery_is_approved'],
      'is_available': row['delivery_is_available'],
    });
  }

  @override
  Future<List<DeliveryAssignment>> listAvailableJobs(String partnerId) async =>
      _hydrateRows(await _rpc('list_available_delivery_assignments', {}));

  @override
  Future<List<DeliveryAssignment>> listForPartner(String partnerId) async =>
      _hydrateRows(await _rpc('list_my_delivery_assignments', {}));

  @override
  Future<DeliveryAssignment?> findForStudentOrder({
    required String studentId,
    required String orderId,
  }) async {
    final rows = await _hydrateRows(
      await _rpc('get_student_delivery_assignment', {
        'p_student_id': studentId,
        'p_order_id': orderId,
      }),
    );
    return rows.isEmpty ? null : rows.single;
  }

  @override
  Future<List<DeliveryAssignment>> listForShop({
    required String shopId,
    required String actorId,
  }) async => _hydrateRows(
    await _rpc('list_shop_delivery_assignments', {'p_shop_id': shopId}),
  );

  @override
  Future<DeliveryPartner> setAvailability({
    required String partnerId,
    required bool available,
  }) async {
    final response = await _rpc('set_delivery_partner_availability', {
      'p_is_available': available,
    });
    if (response is! Map) {
      throw const FormatException('Invalid partner availability response.');
    }
    return DeliveryPartner.fromMap(Map<String, dynamic>.from(response));
  }

  @override
  Future<DeliveryAssignment> createOffer({
    required Order order,
    required String actorId,
    required String assignedShopId,
  }) async =>
      _hydrate(await _rpc('create_delivery_offer', {'p_order_id': order.id}));

  @override
  Future<DeliveryAssignment> accept({
    required String assignmentId,
    required String partnerId,
  }) async => _hydrate(
    await _rpc('accept_delivery_assignment', {'p_assignment_id': assignmentId}),
  );

  @override
  Future<DeliveryAssignment> reject({
    required String assignmentId,
    required String partnerId,
    required String reason,
  }) async => _hydrate(
    await _rpc('reject_delivery_assignment', {
      'p_assignment_id': assignmentId,
      'p_reason': reason.trim(),
    }),
  );

  @override
  Future<DeliveryAssignment> confirmPickup({
    required String assignmentId,
    required String partnerId,
  }) async => _hydrate(
    await _rpc('confirm_delivery_pickup', {'p_assignment_id': assignmentId}),
  );

  @override
  Future<DeliveryAssignment> confirmDelivery({
    required String assignmentId,
    required String partnerId,
    required String confirmationCode,
  }) async => _hydrate(
    await _rpc('confirm_delivery_completion', {
      'p_assignment_id': assignmentId,
      'p_confirmation_code': confirmationCode.trim(),
    }),
  );

  @override
  Future<DeliveryAssignment> reassign({
    required String assignmentId,
    required String actorId,
    required String assignedShopId,
  }) async => _hydrate(
    await _rpc('reassign_delivery_assignment', {
      'p_assignment_id': assignmentId,
      'p_shop_id': assignedShopId,
    }),
  );

  @override
  Future<DeliveryAssignment> cancel({
    required String assignmentId,
    required String actorId,
    required String assignedShopId,
  }) async => _hydrate(
    await _rpc('cancel_delivery_assignment', {
      'p_assignment_id': assignmentId,
      'p_shop_id': assignedShopId,
    }),
  );
}

final deliveryAssignmentRepositoryProvider =
    Provider<DeliveryAssignmentRepository?>((ref) {
      try {
        return SupabaseDeliveryAssignmentRepository(Supabase.instance.client);
      } catch (_) {
        return null;
      }
    });
