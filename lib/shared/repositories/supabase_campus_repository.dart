import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_item.dart';
import '../models/counter_sale_receipt.dart';
import '../models/counter_transaction.dart';
import '../models/pickup_qr_preview.dart';
import '../models/pickup_qr_token.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/order_submission.dart';
import '../models/owner_financial_summary.dart';
import '../models/shop.dart';
import '../models/student_counter_claim_token.dart';
import 'mock_campus_repository.dart';

/// Supabase Integration Repository with fallback to deterministic campus data
class SupabaseCampusRepository {
  final MockCampusRepository _fallbackRepo = MockCampusRepository.instance;
  final StreamController<List<Order>> _ordersRealtimeController =
      StreamController<List<Order>>.broadcast();

  Stream<List<Order>> get ordersRealtimeStream =>
      _ordersRealtimeController.stream;

  bool get isSupabaseInitialized {
    try {
      return Supabase.instance.client.auth.currentSession != null ||
          Supabase.instance.client.rest.headers.containsKey('apikey');
    } catch (_) {
      return false;
    }
  }

  /// Fetches shops from Supabase. Fixtures are used only when Supabase is
  /// not configured; an empty or failed live query is never replaced by samples.
  Future<List<Shop>> fetchShops() async {
    if (isSupabaseInitialized) {
      try {
        final response = await Supabase.instance.client.from('shops').select();
        return response.map((json) {
          return Shop(
            id: json['id'] as String,
            name: json['name'] as String,
            type: _parseShopType(json['type'] as String),
            location: json['location'] as String,
            timing: json['timing'] as String,
            rating: (json['rating'] as num).toDouble(),
            totalReviews: json['total_reviews'] as int,
            isOpen: json['is_open'] as bool,
            bannerUrl: json['banner_url'] as String,
            description: json['description'] as String? ?? '',
            tags: List<String>.from(json['tags'] ?? []),
          );
        }).toList();
      } catch (_) {
        rethrow;
      }
    }

    await Future.delayed(const Duration(milliseconds: 100));
    return _fallbackRepo.shops;
  }

  /// Fetches menu items for a shop from Supabase PostgreSQL
  Future<List<MenuItem>> fetchMenuItemsForShop(String shopId) async {
    if (isSupabaseInitialized) {
      try {
        final response = await Supabase.instance.client
            .from('menu_items')
            .select()
            .eq('shop_id', shopId);
        return response.map((json) {
          return MenuItem(
            id: json['id'] as String,
            shopId: json['shop_id'] as String,
            name: json['name'] as String,
            description: json['description'] as String,
            price: (json['price'] as num).toDouble(),
            category: json['category'] as String,
            imageUrl: json['image_url'] as String,
            isVeg: json['is_veg'] as bool,
            isAvailable: json['is_available'] as bool,
            preparationTimeMinutes: json['prep_time_minutes'] as int,
            rating: (json['rating'] as num).toDouble(),
          );
        }).toList();
      } catch (_) {
        rethrow;
      }
    }

    await Future.delayed(const Duration(milliseconds: 100));
    return _fallbackRepo.getItemsForShop(shopId);
  }

  /// Backwards-compatible entry point for callers that still pass cart fields.
  Future<Order> placeOrderTransaction({
    required String shopId,
    required String shopName,
    required String studentId,
    required String studentName,
    required List<CartItem> items,
    required String? couponCode,
    required String idempotencyKey,
  }) {
    final request = OrderSubmissionRequest.create(
      studentId: studentId,
      shopId: shopId,
      items: items,
      couponCode: couponCode,
      idempotencyKey: idempotencyKey,
    );
    return submitOrderRequest(
      request: request,
      shopName: shopName,
      studentName: studentName,
    );
  }

  /// Sends a validated request to the authenticated, server-authoritative RPC.
  /// A local catalog or fixture can never produce an order confirmation.
  Future<Order> submitOrderRequest({
    required OrderSubmissionRequest request,
    required String shopName,
    required String studentName,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError(
        'Orders cannot be placed while the campus service is offline.',
      );
    }

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null || user.id != request.studentId) {
      throw const AuthException('Sign in again before placing your order.');
    }

    final response = await client.rpc(
      'process_order_transaction_secure',
      params: request.toRpcParameters(),
    );
    final receipt = OrderSubmissionReceipt.fromRpcResponse(response);
    final order = receipt.toOrder(
      request,
      shopName: shopName,
      studentName: studentName,
    );
    _ordersRealtimeController.add([order]);
    return order;
  }

  /// Loads shop orders through the orders RLS policy.
  Future<List<Order>> fetchOrdersForShop(String shopId) async {
    if (!isSupabaseInitialized) return const [];
    final rows = await Supabase.instance.client
        .from('orders')
        .select(
          'id, shop_id, shop_name, student_id, student_name, total_amount, status, created_at, is_delivery, delivery_location, delivery_partner_id, status_updated_at, response_deadline_at, payment_method, payment_status, refund_status, refund_amount, pickup_activated_at, pickup_expires_at, pickup_redeemed_at, order_items(*)',
        )
        .eq('shop_id', shopId)
        .order('created_at', ascending: false);
    return rows.map(_orderFromRow).toList();
  }

  /// Loads only the authenticated student's order history. The explicit filter
  /// improves query efficiency; the database RLS policy remains authoritative.
  Future<List<Order>> fetchOrdersForStudent() async {
    if (!isSupabaseInitialized) return const [];
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('Sign in to view your orders.');
    final rows = await client
        .from('orders')
        .select('*, order_items(*)')
        .eq('student_id', user.id)
        .order('created_at', ascending: false);
    return rows.map(_orderFromRow).toList();
  }

  Order _orderFromRow(Map<String, dynamic> row) {
    final shopId = row['shop_id'] as String;
    final itemRows = row['order_items'] as List<dynamic>? ?? const [];
    final items = itemRows.map((rawItem) {
      final item = rawItem as Map<String, dynamic>;
      final menuItem = MenuItem(
        id: item['menu_item_id'] as String,
        shopId: shopId,
        name: item['item_name'] as String,
        description: '',
        price: (item['unit_price'] as num).toDouble(),
        category: 'Order item',
        imageUrl: '',
      );
      return CartItem(
        item: menuItem,
        quantity: item['quantity'] as int,
        selectedOption: item['custom_option'] as String?,
      );
    }).toList();
    return Order(
      id: row['id'] as String,
      shopId: shopId,
      shopName: row['shop_name'] as String,
      studentId: row['student_id'] as String,
      studentName: row['student_name'] as String,
      items: items,
      totalAmount: (row['total_amount'] as num).toDouble(),
      status: _parseOrderStatus(row['status'] as String),
      createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
      // Shop order queues do not need the student's secret QR token. Pickup
      // verification accepts the token only through the dedicated RPC.
      pickupToken: row['pickup_token'] as String? ?? '',
      isDelivery: row['is_delivery'] as bool? ?? false,
      deliveryLocation: row['delivery_location'] as String?,
      deliveryPartnerId: row['delivery_partner_id'] as String?,
      statusUpdatedAt: DateTime.tryParse(
        row['status_updated_at'] as String? ?? '',
      )?.toLocal(),
      responseDeadlineAt: DateTime.tryParse(
        row['response_deadline_at'] as String? ?? '',
      )?.toLocal(),
      pickupExpiresAt: DateTime.tryParse(
        row['pickup_expires_at'] as String? ?? '',
      )?.toLocal(),
      pickupRedeemedAt: DateTime.tryParse(
        row['pickup_redeemed_at'] as String? ?? '',
      )?.toLocal(),
      pickupPassActive:
          row['pickup_activated_at'] != null && row['payment_status'] == 'paid',
      paymentStatus: row['payment_status'] as String? ?? 'pending',
      paymentMethod: row['payment_method'] as String? ?? 'cash_at_pickup',
      refundStatus: _parseRefundStatus(
        row['refund_status'] as String? ?? 'not_applicable',
      ),
      refundAmount: (row['refund_amount'] as num?)?.toDouble() ?? 0,
    );
  }

  RefundStatus _parseRefundStatus(String status) => switch (status) {
    'not_applicable' => RefundStatus.notApplicable,
    'pending' => RefundStatus.pending,
    'processed' => RefundStatus.processed,
    'failed' => RefundStatus.failed,
    _ => throw FormatException(
      'Unsupported refund status from server: $status',
    ),
  };

  OrderStatus _parseOrderStatus(String status) {
    switch (status) {
      case 'pending_acceptance':
        return OrderStatus.pendingAcceptance;
      case 'placed':
        return OrderStatus.placed;
      case 'accepted':
        return OrderStatus.accepted;
      case 'rejected':
        return OrderStatus.rejected;
      case 'expired':
        return OrderStatus.expired;
      case 'preparing':
        return OrderStatus.preparing;
      case 'ready_for_pickup':
        return OrderStatus.readyForPickup;
      case 'out_for_delivery':
        return OrderStatus.outForDelivery;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      case 'failed':
        return OrderStatus.failed;
      default:
        throw FormatException('Unsupported order status from server: $status');
    }
  }

  /// Atomically accepts or rejects an order on the server. The backend checks
  /// the authenticated user's shop assignment and allows only one decision.
  Future<void> decideOrderRequest({
    required String orderId,
    required bool accept,
    String? rejectionReason,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Shop order responses require the campus service.');
    }
    final response = await Supabase.instance.client.rpc(
      'decide_order_request',
      params: {
        'p_order_id': orderId,
        'p_decision': accept ? 'accepted' : 'rejected',
        'p_rejection_reason': rejectionReason,
      },
    );
    if (response is! Map || response['success'] != true) {
      throw StateError(
        response is Map && response['status'] == 'expired'
            ? 'The response deadline has passed.'
            : 'This order was already answered or is no longer available.',
      );
    }
  }

  /// Advances only backend-approved shop order transitions.
  Future<void> advanceOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Order updates require the campus service.');
    }
    final backendStatus = switch (status) {
      OrderStatus.preparing => 'preparing',
      OrderStatus.readyForPickup => 'ready_for_pickup',
      _ => throw ArgumentError('Unsupported shop order status.'),
    };
    final response = await Supabase.instance.client.rpc(
      'advance_order_status',
      params: {'p_order_id': orderId, 'p_new_status': backendStatus},
    );
    if (response is! Map || response['success'] != true) {
      throw StateError('The order status was not updated by the server.');
    }
  }

  /// Cancels the authenticated student's request only while it awaits a shop decision.
  Future<void> cancelStudentOrder(String orderId) async {
    if (!isSupabaseInitialized) {
      throw StateError('Order cancellation requires the campus service.');
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException('Sign in to cancel this order.');
    }
    final response = await client.rpc(
      'cancel_student_order',
      params: {'p_order_id': orderId},
    );
    if (response is! Map || response['success'] != true) {
      throw StateError(
        'Only an order awaiting shop response can be cancelled.',
      );
    }
  }

  /// Issues a two-minute identity QR for the authenticated verified KIOT student.
  Future<StudentCounterClaimToken> createStudentCounterClaimToken() async {
    if (!isSupabaseInitialized) {
      throw StateError('Student receipt linking requires the campus service.');
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in with your verified KIOT account first.',
      );
    }
    final response = await client.rpc('create_counter_claim_token');
    return StudentCounterClaimToken.fromRpcResponse(response);
  }

  /// Loads one page of receipts linked to the authenticated student. Fetches
  /// one extra row to report whether a next page exists; RLS remains authoritative.
  Future<CounterTransactionPage> fetchCounterTransactionPageForStudent({
    required int offset,
    required int pageSize,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Counter purchase history requires the campus service.');
    }
    if (offset < 0 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError(
        'Transaction page must be 1–100 rows with a non-negative offset.',
      );
    }
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to view your purchases.');
    }
    final rows = await client
        .from('counter_transactions')
        .select(
          'id, shop_id, student_id, amount, payment_method, payment_status, created_at, qr_expires_at, qr_redeemed_at, counter_transaction_items(item_name, unit_price, quantity)',
        )
        .eq('student_id', user.id)
        .order('created_at', ascending: false)
        .order('id', ascending: true)
        .range(offset, offset + pageSize);
    final transactions = <CounterTransaction>[];
    for (final row in rows) {
      if (row['student_id'] != user.id) {
        throw StateError('The service returned a receipt for another account.');
      }
      transactions.add(CounterTransaction.fromRow(row));
    }
    return CounterTransactionPage(
      transactions: transactions.take(pageSize).toList(growable: false),
      hasNextPage: transactions.length > pageSize,
    );
  }

  /// Returns a server-calculated financial summary for an assigned shop.
  /// The RPC checks role and shop scope; the client never totals live revenue.
  Future<OwnerFinancialSummary> fetchOwnerFinancialSummary({
    required String shopId,
    required DateTime from,
    required DateTime to,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Financial reports require the campus service.');
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in as assigned shop staff to view reports.',
      );
    }
    final response = await client.rpc(
      'owner_financial_summary',
      params: {
        'p_shop_id': shopId,
        'p_from': from.toUtc().toIso8601String(),
        'p_to': to.toUtc().toIso8601String(),
      },
    );
    if (response is! Map) {
      throw const FormatException(
        'The service returned an invalid financial report.',
      );
    }
    return OwnerFinancialSummary.fromJson(Map<String, dynamic>.from(response));
  }

  /// Reads persisted cash sales for an authorized shop. RLS remains the
  /// authority; the explicit shop filter keeps the response narrow.
  Future<List<CounterTransaction>> fetchCounterTransactionsForShop(
    String shopId, {
    int offset = 0,
    int pageSize = 50,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Transaction history requires the campus service.');
    }
    if (shopId.trim().isEmpty) {
      throw ArgumentError.value(shopId, 'shopId', 'Shop ID is required.');
    }
    if (offset < 0 || pageSize < 1 || pageSize > 100) {
      throw ArgumentError(
        'Transaction page must be 1–100 rows with a non-negative offset.',
      );
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in as assigned shop staff to view sales.',
      );
    }
    final rows = await client
        .from('counter_transactions')
        .select(
          'id, shop_id, amount, payment_method, payment_status, created_at, '
          'qr_expires_at, qr_redeemed_at, '
          'counter_transaction_items(item_name, unit_price, quantity)',
        )
        .eq('shop_id', shopId)
        .order('created_at', ascending: false)
        .range(offset, offset + pageSize - 1);
    return rows
        .map((row) => CounterTransaction.fromRow(row))
        .toList(growable: false);
  }

  /// Records a cash sale through the assigned-shop server transaction.
  /// Product prices and stock are resolved by the RPC; client totals are ignored.
  Future<CounterSaleReceipt> createCounterCashSale({
    required String shopId,
    required List<CartItem> items,
    required String idempotencyKey,
    String? studentClaimToken,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Counter sales require the campus service.');
    }
    if (items.isEmpty) throw ArgumentError('Add at least one item.');
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in as assigned shop staff to record a sale.',
      );
    }
    final claimToken = studentClaimToken?.trim();
    if (claimToken != null && !PickupQrToken.isStudentClaim(claimToken)) {
      throw const FormatException('Student identity QR is invalid.');
    }
    final params = <String, dynamic>{
      'p_shop_id': shopId,
      'p_items': items
          .map(
            (line) => {'menu_item_id': line.item.id, 'quantity': line.quantity},
          )
          .toList(growable: false),
      'p_cash_received_confirmed': true,
      'p_idempotency_key': idempotencyKey,
    };
    if (claimToken != null) params['p_student_claim_token'] = claimToken;
    final response = await client.rpc(
      claimToken == null
          ? 'create_counter_cash_sale'
          : 'create_counter_cash_sale_for_student',
      params: params,
    );
    if (response is Map && response['status'] == 'duplicate_request') {
      throw StateError(
        'This request was already recorded. Check transaction history before trying again.',
      );
    }
    return CounterSaleReceipt.fromRpcResponse(response);
  }

  /// Confirms cash for a ready, non-delivery pickup order. The server activates
  /// and returns its single-use QR only after the assigned staff confirms cash.
  Future<void> confirmOrderCashPayment(String orderId) async {
    if (!isSupabaseInitialized) {
      throw StateError('Payment confirmation requires the campus service.');
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in as assigned shop staff to confirm cash.',
      );
    }
    final response = await client.rpc(
      'confirm_order_cash_payment',
      params: {'p_order_id': orderId},
    );
    if (response is! Map ||
        response['success'] != true ||
        response['status'] != 'paid') {
      throw StateError(
        response is Map && response['status'] == 'already_paid'
            ? 'Cash was already confirmed. Refresh the order before continuing.'
            : 'The service did not confirm cash payment.',
      );
    }
  }

  /// Previews a pickup QR through an authorized, read-only server RPC. Final
  /// handover must still call redeemPickupToken, which revalidates atomically.
  Future<PickupQrPreview> previewPickupToken({
    required String shopId,
    required String pickupToken,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Pickup verification requires the campus service.');
    }
    final parsedToken = PickupQrToken.tryParse(pickupToken);
    if (parsedToken == null ||
        parsedToken.kind == PickupQrTokenKind.studentClaim) {
      throw const FormatException('Enter a valid pickup token.');
    }
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in as assigned shop staff to preview pickup.',
      );
    }
    final response = await client.rpc(
      'preview_pickup_qr',
      params: {'p_shop_id': shopId, 'p_qr_token': pickupToken},
    );
    return PickupQrPreview.fromRpcResponse(response);
  }

  /// Redeems an opaque pickup token through the server's row-locked transaction.
  Future<String> redeemPickupToken({
    required String shopId,
    required String pickupToken,
  }) async {
    if (!isSupabaseInitialized) {
      throw StateError('Pickup verification requires the campus service.');
    }
    final parsedToken = PickupQrToken.tryParse(pickupToken);
    if (parsedToken == null ||
        parsedToken.kind == PickupQrTokenKind.studentClaim) {
      throw const FormatException('Enter a valid pickup token.');
    }
    final isCounterToken = parsedToken.kind == PickupQrTokenKind.counterSale;
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      throw const AuthException(
        'Sign in as assigned shop staff to verify pickup.',
      );
    }
    final response = await client.rpc(
      isCounterToken ? 'redeem_counter_sale_qr' : 'redeem_pickup_token',
      params: {
        'p_shop_id': shopId,
        ...(isCounterToken
            ? {'p_qr_token': pickupToken}
            : {'p_pickup_token': pickupToken}),
      },
    );
    if (response is! Map) {
      throw const FormatException(
        'The service returned an invalid pickup response.',
      );
    }
    if (response['success'] != true || response['status'] != 'redeemed') {
      final status = response['status'] as String? ?? 'invalid';
      throw StateError(switch (status) {
        'expired' => 'This pickup pass has expired.',
        'already_redeemed' => 'This pickup pass has already been used.',
        'wrong_status' => 'This order is not ready for pickup.',
        'wrong_shop' => 'This QR belongs to a different shop.',
        _ => 'Pickup pass was not accepted for this shop.',
      });
    }
    final orderId = response[isCounterToken ? 'transaction_id' : 'order_id'];
    if (orderId is! String || orderId.isEmpty) {
      throw const FormatException(
        'The service omitted the redeemed transaction reference.',
      );
    }
    return orderId;
  }

  ShopType _parseShopType(String typeStr) {
    switch (typeStr) {
      case 'bBlockFoodCourt':
        return ShopType.bBlockFoodCourt;
      case 'xeroxCentre':
        return ShopType.xeroxCentre;
      case 'juiceShop':
        return ShopType.juiceShop;
      case 'stationeryShop':
        return ShopType.stationeryShop;
      default:
        return ShopType.mainFoodCourt;
    }
  }

  void dispose() {
    _ordersRealtimeController.close();
  }
}

/// Global Provider for Supabase Campus Repository
final supabaseCampusRepositoryProvider = Provider<SupabaseCampusRepository>((
  ref,
) {
  final repo = SupabaseCampusRepository();
  ref.onDispose(repo.dispose);
  return repo;
});
