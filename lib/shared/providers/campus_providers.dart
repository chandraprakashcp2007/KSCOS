import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/user_role.dart';
import '../models/shop.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../models/cart_state.dart';
import '../models/order.dart';
import '../repositories/cart_persistence.dart';
import '../../core/services/supabase_auth_service.dart';
import '../repositories/catalog_cache.dart';
import '../repositories/mock_campus_repository.dart';

/// 1. Current Active User Role Provider
final userRoleProvider = NotifierProvider<UserRoleNotifier, UserRole>(() {
  return UserRoleNotifier();
});

class UserRoleNotifier extends Notifier<UserRole> {
  @override
  UserRole build() => UserRole.student;

  void setRole(UserRole role) {
    state = role;
  }
}

/// 2. Campus Shops Provider
final campusShopsProvider = Provider<List<Shop>>((ref) {
  final cached = ref.watch(cachedShopsProvider).asData?.value;
  if (cached != null && cached.items.isNotEmpty) {
    return cached.items;
  }
  return MockCampusRepository.instance.shops;
});

/// 3. Menu Items by Shop Provider
final shopMenuItemsProvider = Provider.family<List<MenuItem>, String>((
  ref,
  shopId,
) {
  final cached = ref.watch(cachedShopMenuItemsProvider(shopId)).asData?.value;
  if (cached != null && cached.items.isNotEmpty) {
    return cached.items;
  }
  return MockCampusRepository.instance.getItemsForShop(shopId);
});

/// 4. Cart state and local persistence boundary.
final cartPersistenceProvider = Provider<CartPersistence>((ref) {
  final isDemo = ref.watch(supabaseAuthServiceProvider).currentSession.isDemo;
  return SharedPreferencesCartPersistence(
    storageKey: isDemo ? 'kscos.student_demo_cart.v1' : 'kscos.student_cart.v1',
  );
});

final cartProvider = NotifierProvider<CartNotifier, CartState>(() {
  return CartNotifier();
});

class CartNotifier extends Notifier<CartState> {
  int _editRevision = 0;
  bool _disposed = false;
  Object? _persistenceError;
  Future<void> _writeQueue = Future<void>.value();
  Future<void> _restoreFuture = Future<void>.value();

  Object? get persistenceError => _persistenceError;
  Future<void> get restoreCompletion => _restoreFuture;

  @override
  CartState build() {
    final persistence = ref.watch(cartPersistenceProvider);
    ref.onDispose(() => _disposed = true);
    _restoreFuture = _restore(persistence);
    return const CartState();
  }

  Future<void> _restore(CartPersistence persistence) async {
    final revisionAtStart = _editRevision;
    try {
      final restored = await persistence.load();
      if (_disposed) return;
      if (_editRevision != revisionAtStart) {
        _queuePersist(persistence, state);
        return;
      }
      if (restored != null) state = restored;
      _persistenceError = null;
    } catch (error) {
      _persistenceError = error;
    }
  }

  void _setState(CartState next, {bool clearPersistence = false}) {
    state = next;
    _editRevision++;
    final persistence = ref.read(cartPersistenceProvider);
    _queuePersist(persistence, next, clear: clearPersistence);
  }

  void _queuePersist(
    CartPersistence persistence,
    CartState snapshot, {
    bool clear = false,
  }) {
    final revision = _editRevision;
    _writeQueue = _writeQueue
        .then((_) async {
          if (_disposed || revision != _editRevision) return;
          if (clear || snapshot.items.isEmpty) {
            await persistence.clear();
          } else {
            await persistence.save(snapshot);
          }
          _persistenceError = null;
        })
        .catchError((Object error) {
          _persistenceError = error;
        });
  }

  Future<void> retryPersistence() async {
    final persistence = ref.read(cartPersistenceProvider);
    _queuePersist(persistence, state, clear: state.items.isEmpty);
    await _writeQueue;
  }

  Future<void> flushPersistence() => _writeQueue;

  /// Adds a reviewed batch as one cart mutation. Validation finishes before state
  /// or durable storage changes, so a rejected reorder preserves the existing cart.
  bool addItemsAtomically(List<CartItem> requested, String shopName) {
    if (requested.isEmpty) return false;
    final shopId = requested.first.item.shopId;
    if (shopId.isEmpty ||
        requested.any(
          (line) =>
              line.item.shopId != shopId ||
              !line.item.isAvailable ||
              !line.item.price.isFinite ||
              line.item.price < 0 ||
              line.quantity < 1 ||
              line.quantity > 99,
        )) {
      return false;
    }
    if (state.items.isNotEmpty &&
        state.activeShopId != null &&
        state.activeShopId != shopId) {
      return false;
    }

    final updated = List<CartItem>.from(state.items);
    for (final line in requested) {
      final existingIndex = updated.indexWhere(
        (existing) =>
            existing.item.id == line.item.id &&
            existing.selectedOption == line.selectedOption,
      );
      if (existingIndex < 0) {
        updated.add(line);
        continue;
      }
      final quantity = updated[existingIndex].quantity + line.quantity;
      if (quantity > 99) return false;
      updated[existingIndex] = updated[existingIndex].copyWith(
        quantity: quantity,
        item: line.item,
      );
    }

    _setState(
      CartState(
        activeShopId: shopId,
        activeShopName: shopName,
        items: updated,
        checkoutIdempotencyKey: const Uuid().v4(),
      ),
    );
    return true;
  }

  /// Adds an item to cart while verifying single-shop rule.
  /// Returns false if cross-shop conflict exists, prompting caller to ask user.
  bool addItem(
    MenuItem item,
    String shopName, {
    int quantity = 1,
    String? option,
  }) {
    if (quantity < 1 ||
        quantity > 99 ||
        !item.isAvailable ||
        !item.price.isFinite ||
        item.price < 0 ||
        item.shopId.isEmpty) {
      return false;
    }

    // If cart has items from another shop, block addition and report conflict.
    if (state.activeShopId != null &&
        state.activeShopId != item.shopId &&
        state.items.isNotEmpty) {
      return false;
    }

    final existingIndex = state.items.indexWhere(
      (ci) => ci.item.id == item.id && ci.selectedOption == option,
    );

    List<CartItem> updatedItems;
    if (existingIndex >= 0) {
      final existing = state.items[existingIndex];
      final updatedQuantity = existing.quantity + quantity;
      if (updatedQuantity > 99) return false;
      final updated = existing.copyWith(quantity: updatedQuantity);
      updatedItems = List<CartItem>.from(state.items)
        ..[existingIndex] = updated;
    } else {
      updatedItems = [
        ...state.items,
        CartItem(item: item, quantity: quantity, selectedOption: option),
      ];
    }

    _setState(
      CartState(
        activeShopId: item.shopId,
        activeShopName: shopName,
        items: updatedItems,
        checkoutIdempotencyKey: const Uuid().v4(),
      ),
    );
    return true;
  }

  bool updateQuantity(
    String itemId,
    int newQuantity, {
    String? selectedOption,
  }) {
    final lineIndex = state.items.indexWhere(
      (line) => line.item.id == itemId && line.selectedOption == selectedOption,
    );
    if (lineIndex < 0) return false;

    if (newQuantity <= 0) {
      removeItem(itemId, selectedOption: selectedOption);
      return true;
    }
    if (newQuantity > 99) return false;

    final line = state.items[lineIndex];
    if (!line.item.isAvailable && newQuantity > line.quantity) return false;

    final updated = List<CartItem>.from(state.items)
      ..[lineIndex] = line.copyWith(quantity: newQuantity);
    _setState(
      state.copyWith(items: updated, checkoutIdempotencyKey: const Uuid().v4()),
    );
    return true;
  }

  void removeItem(String itemId, {String? selectedOption}) {
    final updated = state.items
        .where(
          (line) =>
              line.item.id != itemId || line.selectedOption != selectedOption,
        )
        .toList();
    if (updated.isEmpty) {
      _setState(const CartState(), clearPersistence: true);
    } else {
      _setState(
        state.copyWith(
          items: updated,
          checkoutIdempotencyKey: const Uuid().v4(),
        ),
      );
    }
  }

  void clearCart() {
    _setState(const CartState(), clearPersistence: true);
  }
}

/// 5. Campus Orders StateNotifier
final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(() {
  return OrdersNotifier();
});

class OrdersNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() => const [];

  void placeOrder(Order newOrder) {
    state = [newOrder, ...state];
  }
}
