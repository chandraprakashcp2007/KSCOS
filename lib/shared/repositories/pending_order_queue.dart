import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/order_submission.dart';

enum PendingOperationStatus { queued, processing, completed, failed }

/// A deterministic server rejection that needs changed input before retrying.
class PendingOrderRejected implements Exception {
  const PendingOrderRejected(this.message);
  final String message;

  @override
  String toString() => message;
}

class PendingOrderOperation {
  const PendingOrderOperation({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.shopId,
    required this.shopName,
    required this.couponCode,
    required this.idempotencyKey,
    required this.items,
    required this.status,
    required this.createdAt,
    required this.attempts,
    this.nextAttemptAt,
    this.lastAttemptAt,
    this.lastError,
    this.serverOrderId,
    this.confirmedTotal,
    this.retryable = true,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String shopId;
  final String shopName;
  final String couponCode;
  final String idempotencyKey;
  final List<CartItem> items;
  final PendingOperationStatus status;
  final DateTime createdAt;
  final int attempts;
  final DateTime? nextAttemptAt;
  final DateTime? lastAttemptAt;
  final String? lastError;
  final String? serverOrderId;
  final double? confirmedTotal;
  final bool retryable;

  factory PendingOrderOperation.fromRequest({
    required OrderSubmissionRequest request,
    required String studentName,
    required String shopName,
    DateTime? createdAt,
  }) => PendingOrderOperation(
    id: request.idempotencyKey,
    studentId: request.studentId,
    studentName: studentName,
    shopId: request.shopId,
    shopName: shopName,
    couponCode: request.couponCode,
    idempotencyKey: request.idempotencyKey,
    items: List.unmodifiable(request.items),
    status: PendingOperationStatus.queued,
    createdAt: createdAt ?? DateTime.now(),
    attempts: 0,
  );

  OrderSubmissionRequest buildRequest() => OrderSubmissionRequest.create(
    studentId: studentId,
    shopId: shopId,
    items: items,
    couponCode: couponCode.isEmpty ? null : couponCode,
    idempotencyKey: idempotencyKey,
  );

  PendingOrderOperation copyWith({
    PendingOperationStatus? status,
    int? attempts,
    DateTime? nextAttemptAt,
    bool clearNextAttemptAt = false,
    DateTime? lastAttemptAt,
    String? lastError,
    bool clearLastError = false,
    String? serverOrderId,
    double? confirmedTotal,
    bool? retryable,
  }) => PendingOrderOperation(
    id: id,
    studentId: studentId,
    studentName: studentName,
    shopId: shopId,
    shopName: shopName,
    couponCode: couponCode,
    idempotencyKey: idempotencyKey,
    items: items,
    status: status ?? this.status,
    createdAt: createdAt,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: clearNextAttemptAt
        ? null
        : nextAttemptAt ?? this.nextAttemptAt,
    lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    lastError: clearLastError ? null : lastError ?? this.lastError,
    serverOrderId: serverOrderId ?? this.serverOrderId,
    confirmedTotal: confirmedTotal ?? this.confirmedTotal,
    retryable: retryable ?? this.retryable,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'student_id': studentId,
    'student_name': studentName,
    'shop_id': shopId,
    'shop_name': shopName,
    'coupon_code': couponCode,
    'idempotency_key': idempotencyKey,
    'items': items
        .map(
          (line) => {
            'item': _menuItemToMap(line.item),
            'quantity': line.quantity,
            'selected_option': line.selectedOption,
            'print_details': line.printDetails,
          },
        )
        .toList(growable: false),
    'status': status.name,
    'created_at': createdAt.toUtc().toIso8601String(),
    'attempts': attempts,
    'next_attempt_at': nextAttemptAt?.toUtc().toIso8601String(),
    'last_attempt_at': lastAttemptAt?.toUtc().toIso8601String(),
    'last_error': lastError,
    'server_order_id': serverOrderId,
    'confirmed_total': confirmedTotal,
    'retryable': retryable,
  };

  factory PendingOrderOperation.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'];
    final id = map['id'];
    final studentId = map['student_id'];
    final shopId = map['shop_id'];
    final key = map['idempotency_key'];
    final statusName = map['status'];
    final createdAt = DateTime.tryParse(map['created_at'] as String? ?? '');
    final status = PendingOperationStatus.values
        .where((value) => value.name == statusName)
        .firstOrNull;
    if (id is! String ||
        studentId is! String ||
        shopId is! String ||
        key is! String ||
        id != key ||
        status == null ||
        createdAt == null ||
        rawItems is! List ||
        rawItems.isEmpty ||
        map['attempts'] is! int ||
        (map['attempts'] as int) < 0) {
      throw const FormatException('Pending order record is invalid.');
    }
    final items = <CartItem>[];
    for (final raw in rawItems) {
      if (raw is! Map || raw['item'] is! Map || raw['quantity'] is! int) {
        throw const FormatException('Pending order item is invalid.');
      }
      final option = raw['selected_option'];
      final printDetails = raw['print_details'];
      if ((option != null && option is! String) ||
          (printDetails != null && printDetails is! Map)) {
        throw const FormatException('Pending order options are invalid.');
      }
      items.add(
        CartItem(
          item: _menuItemFromMap(Map<String, dynamic>.from(raw['item'] as Map)),
          quantity: raw['quantity'] as int,
          selectedOption: option as String?,
          printDetails: printDetails == null
              ? null
              : Map<String, dynamic>.from(printDetails as Map),
        ),
      );
    }
    final operation = PendingOrderOperation(
      id: id,
      studentId: studentId,
      studentName: map['student_name'] as String? ?? '',
      shopId: shopId,
      shopName: map['shop_name'] as String? ?? '',
      couponCode: map['coupon_code'] as String? ?? '',
      idempotencyKey: key,
      items: List.unmodifiable(items),
      status: status,
      createdAt: createdAt.toLocal(),
      attempts: map['attempts'] as int,
      nextAttemptAt: _date(map['next_attempt_at']),
      lastAttemptAt: _date(map['last_attempt_at']),
      lastError: map['last_error'] as String?,
      serverOrderId: map['server_order_id'] as String?,
      confirmedTotal: (map['confirmed_total'] as num?)?.toDouble(),
      retryable: map['retryable'] as bool? ?? true,
    );
    operation.buildRequest();
    return operation;
  }
}

DateTime? _date(Object? value) {
  if (value == null) return null;
  if (value is! String) {
    throw const FormatException('Invalid queued order date.');
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null) throw const FormatException('Invalid queued order date.');
  return parsed.toLocal();
}

Map<String, dynamic> _menuItemToMap(MenuItem item) => {
  'id': item.id,
  'shop_id': item.shopId,
  'name': item.name,
  'description': item.description,
  'price': item.price,
  'category': item.category,
  'image_url': item.imageUrl,
  'is_veg': item.isVeg,
  'is_available': item.isAvailable,
  'prep_time_minutes': item.preparationTimeMinutes,
  'rating': item.rating,
  'custom_options': item.customOptions,
};

MenuItem _menuItemFromMap(Map<String, dynamic> map) {
  final id = map['id'];
  final shopId = map['shop_id'];
  final name = map['name'];
  final description = map['description'];
  final price = map['price'];
  final category = map['category'];
  final image = map['image_url'];
  final isVeg = map['is_veg'];
  final available = map['is_available'];
  final prep = map['prep_time_minutes'];
  final rating = map['rating'];
  if (id is! String ||
      shopId is! String ||
      name is! String ||
      description is! String ||
      price is! num ||
      !price.isFinite ||
      price < 0 ||
      category is! String ||
      image is! String ||
      isVeg is! bool ||
      available is! bool ||
      prep is! int ||
      rating is! num ||
      !rating.isFinite) {
    throw const FormatException('Pending order catalog snapshot is invalid.');
  }
  final options = map['custom_options'];
  if (options != null && options is! Map) {
    throw const FormatException('Pending order product options are invalid.');
  }
  return MenuItem(
    id: id,
    shopId: shopId,
    name: name,
    description: description,
    price: price.toDouble(),
    category: category,
    imageUrl: image,
    isVeg: isVeg,
    isAvailable: available,
    preparationTimeMinutes: prep,
    rating: rating.toDouble(),
    customOptions: options == null
        ? null
        : Map<String, dynamic>.from(options as Map),
  );
}

abstract interface class PendingOrderQueueStore {
  Future<List<PendingOrderOperation>> load();
  Future<void> save(List<PendingOrderOperation> operations);
}

class SharedPreferencesPendingOrderQueueStore
    implements PendingOrderQueueStore {
  static const _key = 'orders.pending-operations.v1';

  @override
  Future<List<PendingOrderOperation>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('Invalid pending order queue.');
      }
      return decoded
          .map((entry) {
            if (entry is! Map) {
              throw const FormatException('Invalid pending order entry.');
            }
            return PendingOrderOperation.fromMap(
              Map<String, dynamic>.from(entry),
            );
          })
          .toList(growable: false);
    } catch (_) {
      // Keep the raw value so a failed recovery never silently erases a request.
      rethrow;
    }
  }

  @override
  Future<void> save(List<PendingOrderOperation> operations) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(operations.map((operation) => operation.toMap()).toList()),
    );
  }
}

class PendingOrderQueue {
  PendingOrderQueue(this.store);

  static const maxAttempts = 8;
  static const maxBackoffSeconds = 300;

  final PendingOrderQueueStore store;
  final Set<String> _activeSubmissions = <String>{};

  Future<List<PendingOrderOperation>> list() async {
    final operations = await store.load();
    var recovered = false;
    final safe = operations
        .map((operation) {
          if (operation.status != PendingOperationStatus.processing) {
            return operation;
          }
          recovered = true;
          return operation.copyWith(
            status: PendingOperationStatus.queued,
            lastError: 'Recovered after the app closed during synchronization.',
          );
        })
        .toList(growable: false);
    if (recovered) await store.save(safe);
    return safe;
  }

  Future<PendingOrderOperation?> find(String idempotencyKey) async {
    final operations = await list();
    return operations.where((entry) => entry.id == idempotencyKey).firstOrNull;
  }

  Future<PendingOrderOperation> enqueue({
    required OrderSubmissionRequest request,
    required String studentName,
    required String shopName,
    DateTime? now,
    required String initialError,
    bool retryable = true,
  }) async {
    final operations = (await list()).toList();
    final existing = operations
        .where((entry) => entry.id == request.idempotencyKey)
        .firstOrNull;
    if (existing != null) {
      if (jsonEncode(existing.buildRequest().toRpcParameters()) !=
          jsonEncode(request.toRpcParameters())) {
        throw StateError(
          'This idempotency key belongs to another order request.',
        );
      }
      return existing;
    }
    final operation =
        PendingOrderOperation.fromRequest(
          request: request,
          studentName: studentName,
          shopName: shopName,
          createdAt: now,
        ).copyWith(
          status: retryable
              ? PendingOperationStatus.queued
              : PendingOperationStatus.failed,
          attempts: 1,
          lastAttemptAt: now ?? DateTime.now(),
          nextAttemptAt: retryable
              ? (now ?? DateTime.now()).add(const Duration(seconds: 2))
              : null,
          lastError: initialError,
          retryable: retryable,
        );
    operations.add(operation);
    await store.save(operations);
    return operation;
  }

  Future<PendingOrderOperation?> retryOne({
    required String idempotencyKey,
    required Future<Order> Function(PendingOrderOperation operation) submit,
    DateTime? now,
    bool force = false,
  }) async {
    if (!_activeSubmissions.add(idempotencyKey)) return null;
    try {
      final operations = (await list()).toList();
      final index = operations.indexWhere(
        (entry) => entry.id == idempotencyKey,
      );
      if (index < 0) return null;
      var operation = operations[index];
      if (operation.status == PendingOperationStatus.completed) {
        return operation;
      }
      if (operation.status == PendingOperationStatus.failed &&
          (!force || !operation.retryable)) {
        return operation;
      }
      final attemptedAt = now ?? DateTime.now();
      if (!force &&
          operation.nextAttemptAt != null &&
          attemptedAt.isBefore(operation.nextAttemptAt!)) {
        return operation;
      }

      operation = operation.copyWith(
        status: PendingOperationStatus.processing,
        attempts: operation.attempts + 1,
        lastAttemptAt: attemptedAt,
        clearNextAttemptAt: true,
        clearLastError: true,
      );
      operations[index] = operation;
      await store.save(operations);

      try {
        final confirmedOrder = await submit(operation);
        operation = operation.copyWith(
          status: PendingOperationStatus.completed,
          serverOrderId: confirmedOrder.id,
          confirmedTotal: confirmedOrder.totalAmount,
          clearNextAttemptAt: true,
          clearLastError: true,
        );
        operations[index] = operation;
        await store.save(operations);
        return operation;
      } catch (error) {
        final permanentlyRejected = error is PendingOrderRejected;
        final isFinal =
            permanentlyRejected || operation.attempts >= maxAttempts;
        final delaySeconds = math.min(
          maxBackoffSeconds,
          1 << math.min(operation.attempts, 8),
        );
        operation = operation.copyWith(
          status: isFinal
              ? PendingOperationStatus.failed
              : PendingOperationStatus.queued,
          nextAttemptAt: isFinal
              ? null
              : attemptedAt.add(Duration(seconds: delaySeconds)),
          lastError: error.toString(),
          retryable: !permanentlyRejected,
        );
        operations[index] = operation;
        await store.save(operations);
        return operation;
      }
    } finally {
      _activeSubmissions.remove(idempotencyKey);
    }
  }

  Future<void> syncDue({
    required String studentId,
    required Future<Order> Function(PendingOrderOperation operation) submit,
    DateTime? now,
  }) async {
    final attemptedAt = now ?? DateTime.now();
    final operations = await list();
    for (final operation in operations.where(
      (entry) => entry.studentId == studentId,
    )) {
      if ((operation.status == PendingOperationStatus.queued ||
              operation.status == PendingOperationStatus.processing) &&
          (operation.nextAttemptAt == null ||
              !attemptedAt.isBefore(operation.nextAttemptAt!))) {
        await retryOne(
          idempotencyKey: operation.id,
          submit: submit,
          now: attemptedAt,
        );
      }
    }
  }

  Future<PendingOrderOperation?> retryFailed(String idempotencyKey) async {
    final operations = (await list()).toList();
    final index = operations.indexWhere((entry) => entry.id == idempotencyKey);
    if (index < 0 ||
        operations[index].status != PendingOperationStatus.failed ||
        !operations[index].retryable) {
      return null;
    }
    final queued = operations[index].copyWith(
      status: PendingOperationStatus.queued,
      attempts: 0,
      clearNextAttemptAt: true,
      clearLastError: true,
    );
    operations[index] = queued;
    await store.save(operations);
    return queued;
  }
}

final pendingOrderQueueStoreProvider = Provider<PendingOrderQueueStore>(
  (ref) => SharedPreferencesPendingOrderQueueStore(),
);

final pendingOrderQueueProvider = Provider<PendingOrderQueue>(
  (ref) => PendingOrderQueue(ref.watch(pendingOrderQueueStoreProvider)),
);

final pendingOrderByKeyProvider =
    FutureProvider.family<PendingOrderOperation?, String>((ref, key) {
      return ref.watch(pendingOrderQueueProvider).find(key);
    });
