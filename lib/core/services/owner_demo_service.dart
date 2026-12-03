import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/cart_item.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/order.dart';
import '../../shared/repositories/mock_campus_repository.dart';

/// Local owner demo access is compiled in only with an explicit Dart define.
/// The release-mode check is a second guard: the feature stays disabled even
/// if the define is accidentally supplied to a release build.
class OwnerDemoMode {
  OwnerDemoMode._();

  /// Demo data remains available to isolated repository tests only.
  /// Authentication never grants a session for sample owner data.
  static const bool enabled = false;

  @visibleForTesting
  static bool isEnabled({
    required bool releaseMode,
    required bool buildOptIn,
  }) => false;
}

class OwnerDemoSession {
  final String shopId;
  final String displayName;

  const OwnerDemoSession({
    required this.shopId,
    this.displayName = 'Demo Shop Owner',
  });

  bool get isDemo => true;
}

final ownerDemoSessionProvider =
    NotifierProvider<OwnerDemoSessionNotifier, OwnerDemoSession?>(
      OwnerDemoSessionNotifier.new,
    );

class OwnerDemoSessionNotifier extends Notifier<OwnerDemoSession?> {
  static const demoShopId = 'shop_main_food_court';

  @override
  OwnerDemoSession? build() => null;

  void start() {
    if (!OwnerDemoMode.enabled) {
      throw StateError('Owner demo mode is disabled for this build.');
    }
    ref.read(ownerDemoStoreProvider.notifier).start(demoShopId);
    state = const OwnerDemoSession(shopId: demoShopId);
  }

  void end() {
    ref.read(ownerDemoStoreProvider.notifier).reset();
    state = null;
  }
}

class OwnerDemoData {
  final String? shopId;
  final List<MenuItem> items;
  final List<Order> orders;
  final Map<String, int> stockByItemId;
  final double counterSales;

  const OwnerDemoData({
    this.shopId,
    this.items = const [],
    this.orders = const [],
    this.stockByItemId = const {},
    this.counterSales = 0,
  });

  double get completedOrderSales => orders
      .where((order) => order.status == OrderStatus.completed)
      .fold(0, (total, order) => total + order.totalAmount);

  OwnerDemoData copyWith({
    String? shopId,
    List<MenuItem>? items,
    List<Order>? orders,
    Map<String, int>? stockByItemId,
    double? counterSales,
    bool clearShopId = false,
  }) {
    return OwnerDemoData(
      shopId: clearShopId ? null : shopId ?? this.shopId,
      items: items ?? this.items,
      orders: orders ?? this.orders,
      stockByItemId: stockByItemId ?? this.stockByItemId,
      counterSales: counterSales ?? this.counterSales,
    );
  }
}

final ownerDemoStoreProvider = NotifierProvider<OwnerDemoStore, OwnerDemoData>(
  OwnerDemoStore.new,
);

/// In-memory seeded data for a local owner walkthrough. This store has no
/// Supabase client and is never used by production repository methods.
class OwnerDemoStore extends Notifier<OwnerDemoData> {
  @override
  OwnerDemoData build() => const OwnerDemoData();

  void start(String shopId) {
    final repository = MockCampusRepository.instance;
    final items = repository.getItemsForShop(shopId).toList();
    if (items.isEmpty) {
      state = OwnerDemoData(shopId: shopId);
      return;
    }

    final now = DateTime.now();
    final sampleItems = items.take(3).toList();
    final orderItems = sampleItems
        .take(2)
        .map((item) => CartItem(item: item, quantity: 1))
        .toList(growable: false);
    final total = orderItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
    final orders = <Order>[
      Order(
        id: 'DEMO-1042',
        shopId: shopId,
        shopName: repository.shops.firstWhere((shop) => shop.id == shopId).name,
        studentId: 'demo-student-01',
        studentName: 'Aarav Demo',
        items: orderItems,
        totalAmount: total,
        status: OrderStatus.pendingAcceptance,
        createdAt: now.subtract(const Duration(minutes: 2)),
        pickupToken: 'DEMO-ONLY-NOT-VALID',
      ),
      Order(
        id: 'DEMO-1041',
        shopId: shopId,
        shopName: repository.shops.firstWhere((shop) => shop.id == shopId).name,
        studentId: 'demo-student-02',
        studentName: 'Mira Demo',
        items: orderItems,
        totalAmount: total,
        status: OrderStatus.preparing,
        createdAt: now.subtract(const Duration(minutes: 8)),
        pickupToken: 'DEMO-ONLY-NOT-VALID',
      ),
      Order(
        id: 'DEMO-1038',
        shopId: shopId,
        shopName: repository.shops.firstWhere((shop) => shop.id == shopId).name,
        studentId: 'demo-student-03',
        studentName: 'Dev Demo',
        items: orderItems,
        totalAmount: total,
        status: OrderStatus.completed,
        createdAt: now.subtract(const Duration(hours: 1)),
        pickupToken: 'DEMO-ONLY-NOT-VALID',
      ),
    ];
    state = OwnerDemoData(
      shopId: shopId,
      items: items,
      orders: orders,
      stockByItemId: {for (final item in items) item.id: 12},
    );
  }

  void reset() => state = const OwnerDemoData();

  void setAvailability(String itemId, bool isAvailable) {
    state = state.copyWith(
      items: [
        for (final item in state.items)
          if (item.id == itemId)
            MenuItem(
              id: item.id,
              shopId: item.shopId,
              name: item.name,
              description: item.description,
              price: item.price,
              category: item.category,
              imageUrl: item.imageUrl,
              isVeg: item.isVeg,
              isAvailable: isAvailable,
              preparationTimeMinutes: item.preparationTimeMinutes,
              rating: item.rating,
              customOptions: item.customOptions,
            )
          else
            item,
      ],
    );
  }

  void addItem({
    required String name,
    required double price,
    required String shopId,
  }) {
    if (name.trim().isEmpty || !price.isFinite || price <= 0) return;
    final id = 'demo-item-${DateTime.now().microsecondsSinceEpoch}';
    final item = MenuItem(
      id: id,
      shopId: shopId,
      name: name.trim(),
      description: 'Local demo catalogue item',
      price: price,
      category: 'Demo additions',
      imageUrl: '',
    );
    state = state.copyWith(
      items: [...state.items, item],
      stockByItemId: {...state.stockByItemId, id: 12},
    );
  }

  void decideOrder(String orderId, {required bool accept}) {
    state = state.copyWith(
      orders: [
        for (final order in state.orders)
          if (order.id == orderId &&
              order.status == OrderStatus.pendingAcceptance)
            order.copyWith(
              status: accept ? OrderStatus.accepted : OrderStatus.rejected,
              statusUpdatedAt: DateTime.now(),
            )
          else
            order,
      ],
    );
  }

  void advanceOrder(String orderId, OrderStatus nextStatus) {
    state = state.copyWith(
      orders: [
        for (final order in state.orders)
          if (order.id == orderId &&
              ((order.status == OrderStatus.accepted &&
                      nextStatus == OrderStatus.preparing) ||
                  (order.status == OrderStatus.preparing &&
                      nextStatus == OrderStatus.readyForPickup)))
            order.copyWith(status: nextStatus, statusUpdatedAt: DateTime.now())
          else
            order,
      ],
    );
  }

  bool recordCounterSale(List<CartItem> items) {
    if (items.isEmpty) return false;

    final stock = Map<String, int>.from(state.stockByItemId);
    for (final line in items) {
      final current = stock[line.item.id];
      if (line.quantity < 1 || current == null || current < line.quantity) {
        return false;
      }
      stock[line.item.id] = current - line.quantity;
    }

    final saleTotal = items.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
    state = state.copyWith(
      counterSales: state.counterSales + saleTotal,
      stockByItemId: stock,
    );
    return true;
  }
}
