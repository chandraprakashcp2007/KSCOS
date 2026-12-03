import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'server_page_loader.dart';

class AdminOperationalSummary {
  const AdminOperationalSummary({
    required this.capturedGross,
    required this.recordedRefunds,
    required this.activeStallsCount,
    required this.totalDeliveriesCount,
    this.pendingPaymentsCount = 0,
    this.failedPaymentsCount = 0,
    this.pendingRefundRequestsCount = 0,
    this.openXeroxJobsCount = 0,
    this.activeDeliveryAssignmentsCount = 0,
    this.trackedInventoryProductsCount = 0,
    this.lowStockProductsCount = 0,
    this.outOfStockProductsCount = 0,
  });

  /// Captured online and cash amounts, including transactions later refunded.
  final double capturedGross;

  /// Refund amounts recorded as processed by the existing order/counter schema.
  final double recordedRefunds;

  /// Captured funds less the refunds recorded as processed.
  double get netAfterRecordedRefunds => capturedGross - recordedRefunds;

  final int activeStallsCount;
  final int totalDeliveriesCount;
  final int pendingPaymentsCount;
  final int failedPaymentsCount;
  final int pendingRefundRequestsCount;
  final int openXeroxJobsCount;
  final int activeDeliveryAssignmentsCount;
  final int trackedInventoryProductsCount;
  final int lowStockProductsCount;
  final int outOfStockProductsCount;

  factory AdminOperationalSummary.fromRows({
    required Iterable<Map<String, dynamic>> orders,
    required Iterable<Map<String, dynamic>> counterTransactions,
    required Iterable<Map<String, dynamic>> shops,
    required Iterable<Map<String, dynamic>> deliveries,
    Iterable<Map<String, dynamic>> xeroxJobs = const [],
    Iterable<Map<String, dynamic>> inventory = const [],
  }) {
    double capturedGross = 0;
    double recordedRefunds = 0;
    var pendingPayments = 0;
    var failedPayments = 0;
    var pendingRefundRequests = 0;
    for (final row in orders) {
      final paymentStatus = row['payment_status'];
      if (paymentStatus == 'paid' || paymentStatus == 'refunded') {
        capturedGross += _amount(row, 'total_amount');
      }
      if (row['refund_status'] == 'processed') {
        recordedRefunds += _amount(row, 'refund_amount');
      } else if (row['refund_status'] == 'pending') {
        pendingRefundRequests++;
      }
      if (paymentStatus == 'pending') pendingPayments++;
      if (paymentStatus == 'failed') failedPayments++;
    }
    for (final row in counterTransactions) {
      final paymentStatus = row['payment_status'];
      if (paymentStatus == 'paid' || paymentStatus == 'refunded') {
        final amount = _amount(row, 'amount');
        capturedGross += amount;
        if (paymentStatus == 'refunded') recordedRefunds += amount;
      }
      if (paymentStatus == 'pending') pendingPayments++;
      if (paymentStatus == 'failed') failedPayments++;
    }
    if (recordedRefunds > capturedGross) {
      throw const FormatException(
        'Recorded refunds exceed captured transaction amounts.',
      );
    }
    return AdminOperationalSummary(
      capturedGross: capturedGross,
      recordedRefunds: recordedRefunds,
      activeStallsCount: shops.where((row) => row['is_open'] == true).length,
      totalDeliveriesCount: deliveries
          .where((row) => row['status'] == 'delivered')
          .length,
      pendingPaymentsCount: pendingPayments,
      failedPaymentsCount: failedPayments,
      pendingRefundRequestsCount: pendingRefundRequests,
      openXeroxJobsCount: xeroxJobs
          .where(
            (row) => const {
              'pending',
              'accepted',
              'processing',
            }.contains(row['status']),
          )
          .length,
      activeDeliveryAssignmentsCount: deliveries
          .where(
            (row) => const {
              'offered',
              'accepted',
              'pickedUp',
            }.contains(row['status']),
          )
          .length,
      trackedInventoryProductsCount: inventory.length,
      lowStockProductsCount: inventory.where((row) {
        final quantity = row['quantity'];
        final threshold = row['low_stock_threshold'];
        if (quantity is! int ||
            threshold is! int ||
            quantity < 0 ||
            threshold < 0) {
          throw const FormatException(
            'The server returned invalid inventory quantities.',
          );
        }
        return quantity > 0 && quantity <= threshold;
      }).length,
      outOfStockProductsCount: inventory.where((row) {
        final quantity = row['quantity'];
        if (quantity is! int || quantity < 0) {
          throw const FormatException(
            'The server returned invalid inventory quantities.',
          );
        }
        return quantity == 0;
      }).length,
    );
  }

  static double _amount(Map<String, dynamic> row, String field) {
    final value = row[field];
    if (value is! num || !value.isFinite || value < 0) {
      throw FormatException('The server returned an invalid $field amount.');
    }
    return value.toDouble();
  }

  factory AdminOperationalSummary.empty() => const AdminOperationalSummary(
    capturedGross: 0.0,
    recordedRefunds: 0.0,
    activeStallsCount: 0,
    totalDeliveriesCount: 0,
    pendingPaymentsCount: 0,
    failedPaymentsCount: 0,
    pendingRefundRequestsCount: 0,
    openXeroxJobsCount: 0,
    activeDeliveryAssignmentsCount: 0,
    trackedInventoryProductsCount: 0,
    lowStockProductsCount: 0,
    outOfStockProductsCount: 0,
  );
}

class AdminAuditEvent {
  const AdminAuditEvent({
    required this.id,
    required this.eventType,
    required this.description,
    required this.createdAt,
    this.actorId,
  });

  final String id;
  final String eventType;
  final String description;
  final DateTime createdAt;
  final String? actorId;

  factory AdminAuditEvent.fromOrderEvent(Map<String, dynamic> map) {
    final orderId = map['order_id'] as String? ?? 'Order';
    final from = map['from_status'] as String? ?? 'unknown';
    final to = map['to_status'] as String? ?? 'unknown';
    final dateStr = map['created_at'] as String? ?? '';
    return AdminAuditEvent(
      id: map['id'] as String? ?? '',
      eventType: 'order_status_change',
      description: 'Order #$orderId transitioned from $from to $to',
      createdAt: DateTime.tryParse(dateStr)?.toLocal() ?? DateTime.now(),
      actorId: map['actor_id'] as String?,
    );
  }
}

abstract interface class AdminRepository {
  Future<AdminOperationalSummary> fetchOperationalSummary();
  Future<List<AdminAuditEvent>> fetchAuditEvents();
  Future<void> toggleShopOpenStatus({
    required String shopId,
    required bool isOpen,
  });
  Future<void> assignStaffToShop({
    required String profileId,
    required String shopId,
    required String role,
  });
}

class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._client);

  final SupabaseClient _client;

  Future<void> _requireAdminRole() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in with an administrator account.');
    }
    final profile = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    if (profile?['role'] != 'admin') {
      throw const AuthException(
        'Administrator permissions are required for this action.',
      );
    }
  }

  Future<List<Map<String, dynamic>>> _fetchAllRows(
    String table,
    String columns, {
    String orderBy = 'id',
    String identityField = 'id',
  }) => fetchAllServerPages<Map<String, dynamic>>(
    idOf: (row) => row[identityField] as String? ?? '',
    loadPage: (offset, pageSize) async {
      final rows = await _client
          .from(table)
          .select(columns)
          .order(orderBy, ascending: true)
          .range(offset, offset + pageSize - 1);
      return rows.map((row) => Map<String, dynamic>.from(row)).toList();
    },
  );

  @override
  Future<AdminOperationalSummary> fetchOperationalSummary() async {
    await _requireAdminRole();
    final results = await Future.wait([
      _fetchAllRows(
        'orders',
        'id, total_amount, payment_status, refund_status, refund_amount',
      ),
      _fetchAllRows('counter_transactions', 'id, amount, payment_status'),
      _fetchAllRows('shops', 'id, is_open'),
      _fetchAllRows('delivery_assignments', 'id, status'),
      _fetchAllRows('xerox_jobs', 'id, status'),
      _fetchAllRows(
        'shop_inventory',
        'menu_item_id, shop_id, quantity, low_stock_threshold',
        orderBy: 'menu_item_id',
        identityField: 'menu_item_id',
      ),
    ]);
    return AdminOperationalSummary.fromRows(
      orders: results[0],
      counterTransactions: results[1],
      shops: results[2],
      deliveries: results[3],
      xeroxJobs: results[4],
      inventory: results[5],
    );
  }

  @override
  Future<List<AdminAuditEvent>> fetchAuditEvents() async {
    await _requireAdminRole();
    final rows = await _client
        .from('order_status_events')
        .select('id, order_id, from_status, to_status, actor_id, created_at')
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map((row) => AdminAuditEvent.fromOrderEvent(row)).toList();
  }

  @override
  Future<void> toggleShopOpenStatus({
    required String shopId,
    required bool isOpen,
  }) async {
    await _requireAdminRole();
    if (shopId.trim().isEmpty) {
      throw const FormatException('A shop identifier is required.');
    }
    final updated = await _client
        .from('shops')
        .update({
          'is_open': isOpen,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', shopId)
        .select('id, is_open')
        .maybeSingle();
    if (updated == null || updated['is_open'] != isOpen) {
      throw StateError('The server did not confirm the shop status update.');
    }
  }

  @override
  Future<void> assignStaffToShop({
    required String profileId,
    required String shopId,
    required String role,
  }) async {
    await _requireAdminRole();
    if (role != 'shop_owner' && role != 'shop_employee') {
      throw const FormatException('Invalid staff role assignment.');
    }
    if (profileId.trim().isEmpty || shopId.trim().isEmpty) {
      throw const FormatException('A staff member and shop are required.');
    }
    final updated = await _client
        .from('profiles')
        .update({
          'role': role,
          'assigned_shop_id': shopId,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', profileId)
        .select('id, role, assigned_shop_id')
        .maybeSingle();
    if (updated == null ||
        updated['role'] != role ||
        updated['assigned_shop_id'] != shopId) {
      throw StateError('The server did not confirm the staff assignment.');
    }
  }
}

final adminRepositoryProvider = Provider<AdminRepository?>((ref) {
  try {
    return SupabaseAdminRepository(Supabase.instance.client);
  } catch (_) {
    return null;
  }
});

final adminSummaryProvider = FutureProvider<AdminOperationalSummary>((
  ref,
) async {
  final repo = ref.watch(adminRepositoryProvider);
  if (repo == null) {
    throw StateError('Admin reporting service is not configured.');
  }
  return repo.fetchOperationalSummary();
});

final adminAuditEventsProvider = FutureProvider<List<AdminAuditEvent>>((
  ref,
) async {
  final repo = ref.watch(adminRepositoryProvider);
  if (repo == null) {
    throw StateError('Admin audit service is not configured.');
  }
  return repo.fetchAuditEvents();
});
