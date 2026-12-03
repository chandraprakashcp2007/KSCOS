import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'server_page_loader.dart';

/// Keeps retries of the same adjustment tied to one server idempotency key.
/// A changed payload gets a new key; repeating an unchanged request reuses it.
class InventoryAdjustmentRetryKey {
  String? _requestFingerprint;
  String? _key;

  String forRequest({
    required String shopId,
    required String menuItemId,
    required int quantityDelta,
    required String reason,
    required String Function() createKey,
  }) {
    final fingerprint = jsonEncode([
      shopId,
      menuItemId,
      quantityDelta,
      reason.trim(),
    ]);
    if (_requestFingerprint != fingerprint || _key == null) {
      _requestFingerprint = fingerprint;
      _key = createKey();
    }
    return _key!;
  }
}

class ShopInventoryItem {
  const ShopInventoryItem({
    required this.menuItemId,
    required this.shopId,
    required this.quantity,
    required this.lowStockThreshold,
    required this.updatedAt,
    this.name,
    this.isAvailable,
  });

  final String menuItemId;
  final String shopId;
  final int quantity;
  final int lowStockThreshold;
  final DateTime updatedAt;
  final String? name;
  final bool? isAvailable;

  bool get isLowStock => quantity <= lowStockThreshold;

  factory ShopInventoryItem.fromMap(Map<String, dynamic> row) {
    final id = row['menu_item_id'];
    final shopId = row['shop_id'];
    final quantity = row['quantity'];
    final threshold = row['low_stock_threshold'];
    final updatedAt = DateTime.tryParse(row['updated_at'] as String? ?? '');
    final menuItem = row['menu_items'];
    if (id is! String ||
        shopId is! String ||
        quantity is! int ||
        quantity < 0 ||
        threshold is! int ||
        threshold < 0 ||
        updatedAt == null ||
        (menuItem != null && menuItem is! Map)) {
      throw const FormatException(
        'Inventory response is incomplete or invalid.',
      );
    }
    final menu = menuItem == null
        ? null
        : Map<String, dynamic>.from(menuItem as Map);
    return ShopInventoryItem(
      menuItemId: id,
      shopId: shopId,
      quantity: quantity,
      lowStockThreshold: threshold,
      updatedAt: updatedAt.toLocal(),
      name: menu?['name'] as String?,
      isAvailable: menu?['is_available'] as bool?,
    );
  }
}

class InventoryAdjustmentReceipt {
  const InventoryAdjustmentReceipt({
    required this.movementId,
    required this.menuItemId,
    required this.shopId,
    required this.quantityDelta,
    required this.resultingQuantity,
    required this.createdAt,
  });

  final String movementId;
  final String menuItemId;
  final String shopId;
  final int quantityDelta;
  final int resultingQuantity;
  final DateTime createdAt;

  factory InventoryAdjustmentReceipt.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final itemId = row['menu_item_id'];
    final shopId = row['shop_id'];
    final delta = row['quantity_delta'];
    final quantity = row['resulting_quantity'];
    final createdAt = DateTime.tryParse(row['created_at'] as String? ?? '');
    if (id is! String ||
        itemId is! String ||
        shopId is! String ||
        delta is! int ||
        delta == 0 ||
        quantity is! int ||
        quantity < 0 ||
        createdAt == null) {
      throw const FormatException('Inventory adjustment response is invalid.');
    }
    return InventoryAdjustmentReceipt(
      movementId: id,
      menuItemId: itemId,
      shopId: shopId,
      quantityDelta: delta,
      resultingQuantity: quantity,
      createdAt: createdAt.toLocal(),
    );
  }
}

class InventoryMovementPage {
  const InventoryMovementPage({
    required this.movements,
    required this.hasNextPage,
  });

  final List<ShopInventoryMovement> movements;
  final bool hasNextPage;
}

class ShopInventoryMovement {
  const ShopInventoryMovement({
    required this.id,
    required this.menuItemId,
    required this.shopId,
    required this.quantityDelta,
    required this.resultingQuantity,
    required this.reason,
    required this.createdAt,
    this.actorId,
    this.menuItemName,
  });

  final String id;
  final String menuItemId;
  final String shopId;
  final int quantityDelta;
  final int resultingQuantity;
  final String reason;
  final DateTime createdAt;
  final String? actorId;
  final String? menuItemName;

  factory ShopInventoryMovement.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final menuItemId = row['menu_item_id'];
    final shopId = row['shop_id'];
    final delta = row['quantity_delta'];
    final resulting = row['resulting_quantity'];
    final reason = row['reason'];
    final createdAt = DateTime.tryParse(row['created_at'] as String? ?? '');
    final menuItem = row['menu_items'];
    final menu = menuItem == null
        ? null
        : Map<String, dynamic>.from(menuItem as Map);

    if (id is! String ||
        menuItemId is! String ||
        shopId is! String ||
        delta is! int ||
        resulting is! int ||
        reason is! String ||
        createdAt == null) {
      throw const FormatException('Inventory movement record is invalid.');
    }
    return ShopInventoryMovement(
      id: id,
      menuItemId: menuItemId,
      shopId: shopId,
      quantityDelta: delta,
      resultingQuantity: resulting,
      reason: reason,
      createdAt: createdAt.toLocal(),
      actorId: row['actor_id'] as String?,
      menuItemName: menu?['name'] as String?,
    );
  }
}

class OwnerInventoryAccessPolicy {
  const OwnerInventoryAccessPolicy._();

  static bool canAccess({
    required String? role,
    required String? assignedShopId,
    required String requestedShopId,
  }) =>
      requestedShopId.isNotEmpty &&
      (role == 'admin' ||
          ((role == 'shop_owner' || role == 'shop_employee') &&
              assignedShopId == requestedShopId));
}

abstract interface class OwnerInventoryRepository {
  Future<List<ShopInventoryItem>> listForShop(String shopId);

  Future<InventoryMovementPage> fetchMovementPage({
    required String shopId,
    required int offset,
    required int pageSize,
    DateTime? fromInclusive,
    DateTime? toExclusive,
  });

  Future<InventoryAdjustmentReceipt> adjustStock({
    required String shopId,
    required String menuItemId,
    required int quantityDelta,
    required String reason,
    required String idempotencyKey,
  });

  Future<void> updateItemAvailability({
    required String shopId,
    required String menuItemId,
    required bool isAvailable,
  });
}

/// Client role checks prevent accidental cross-shop requests. Database RLS and
/// the SECURITY DEFINER RPC remain the authoritative authorization boundary.
class SupabaseOwnerInventoryRepository implements OwnerInventoryRepository {
  SupabaseOwnerInventoryRepository(this._client);

  final SupabaseClient _client;

  Future<void> _requireShopAccess(String shopId) async {
    if (shopId.trim().isEmpty) {
      throw const FormatException('A shop is required.');
    }
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Sign in to access inventory.');
    final profile = await _client
        .from('profiles')
        .select('role, assigned_shop_id')
        .eq('id', user.id)
        .maybeSingle();
    if (!OwnerInventoryAccessPolicy.canAccess(
      role: profile?['role'] as String?,
      assignedShopId: profile?['assigned_shop_id'] as String?,
      requestedShopId: shopId,
    )) {
      throw const AuthException(
        'This account cannot access inventory for this shop.',
      );
    }
  }

  @override
  Future<List<ShopInventoryItem>> listForShop(String shopId) async {
    await _requireShopAccess(shopId);
    return fetchAllServerPages<ShopInventoryItem>(
      pageSize: 200,
      idOf: (item) => item.menuItemId,
      loadPage: (offset, pageSize) async {
        final rows = await _client
            .from('shop_inventory')
            .select(
              'menu_item_id, shop_id, quantity, low_stock_threshold, updated_at, menu_items(name, is_available)',
            )
            .eq('shop_id', shopId)
            .order('menu_item_id')
            .range(offset, offset + pageSize - 1);
        return rows
            .map((row) => ShopInventoryItem.fromMap(row))
            .toList(growable: false);
      },
    );
  }

  @override
  Future<InventoryMovementPage> fetchMovementPage({
    required String shopId,
    required int offset,
    required int pageSize,
    DateTime? fromInclusive,
    DateTime? toExclusive,
  }) async {
    if (offset < 0 || pageSize < 1 || pageSize > 100) {
      throw const FormatException('The inventory history page is invalid.');
    }
    if (fromInclusive != null &&
        toExclusive != null &&
        !toExclusive.isAfter(fromInclusive)) {
      throw const FormatException(
        'The inventory history date range is invalid.',
      );
    }
    await _requireShopAccess(shopId);
    var query = _client
        .from('inventory_movements')
        .select(
          'id, menu_item_id, shop_id, actor_id, quantity_delta, resulting_quantity, reason, created_at, menu_items(name)',
        )
        .eq('shop_id', shopId);
    if (fromInclusive != null) {
      query = query.gte('created_at', fromInclusive.toUtc().toIso8601String());
    }
    if (toExclusive != null) {
      query = query.lt('created_at', toExclusive.toUtc().toIso8601String());
    }
    final rows = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + pageSize);
    final parsed = rows
        .map((row) => ShopInventoryMovement.fromMap(row))
        .toList(growable: false);
    if (parsed.any((movement) => movement.shopId != shopId)) {
      throw const AuthException(
        'The service returned inventory from another shop.',
      );
    }
    return InventoryMovementPage(
      movements: parsed.take(pageSize).toList(growable: false),
      hasNextPage: parsed.length > pageSize,
    );
  }

  @override
  Future<InventoryAdjustmentReceipt> adjustStock({
    required String shopId,
    required String menuItemId,
    required int quantityDelta,
    required String reason,
    required String idempotencyKey,
  }) async {
    await _requireShopAccess(shopId);
    if (menuItemId.trim().isEmpty ||
        quantityDelta == 0 ||
        reason.trim().isEmpty ||
        reason.trim().length > 300 ||
        idempotencyKey.trim().isEmpty ||
        idempotencyKey.trim().length > 128) {
      throw const FormatException('Enter a valid stock adjustment and reason.');
    }
    final response = await _client.rpc(
      'adjust_shop_inventory',
      params: {
        'p_shop_id': shopId,
        'p_menu_item_id': menuItemId,
        'p_quantity_delta': quantityDelta,
        'p_reason': reason.trim(),
        'p_idempotency_key': idempotencyKey,
      },
    );
    if (response is! Map) {
      throw const FormatException(
        'The service returned an invalid stock receipt.',
      );
    }
    final receipt = InventoryAdjustmentReceipt.fromMap(
      Map<String, dynamic>.from(response),
    );
    if (receipt.shopId != shopId || receipt.menuItemId != menuItemId) {
      throw const FormatException(
        'The service returned another shop inventory record.',
      );
    }
    return receipt;
  }

  @override
  Future<void> updateItemAvailability({
    required String shopId,
    required String menuItemId,
    required bool isAvailable,
  }) async {
    await _requireShopAccess(shopId);
    if (menuItemId.trim().isEmpty) {
      throw const FormatException('A product ID is required.');
    }
    final updated = await _client
        .from('menu_items')
        .update({
          'is_available': isAvailable,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', menuItemId)
        .eq('shop_id', shopId)
        .select('id, shop_id, is_available')
        .maybeSingle();
    if (updated == null ||
        updated['id'] != menuItemId ||
        updated['shop_id'] != shopId ||
        updated['is_available'] != isAvailable) {
      throw StateError(
        'The server did not confirm the product availability update.',
      );
    }
  }
}

final ownerInventoryRepositoryProvider = Provider<OwnerInventoryRepository?>((
  ref,
) {
  try {
    return SupabaseOwnerInventoryRepository(Supabase.instance.client);
  } catch (_) {
    return null;
  }
});

final ownerInventoryForShopProvider =
    FutureProvider.family<List<ShopInventoryItem>, String>((ref, shopId) async {
      final repository = ref.watch(ownerInventoryRepositoryProvider);
      if (repository == null) {
        throw StateError('Inventory service is not configured.');
      }
      return repository.listForShop(shopId);
    });
