import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/cart_state.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/order.dart';
import '../../shared/models/shop.dart';
import '../../shared/repositories/mock_campus_repository.dart';

/// In-memory demo order store. It has no network client and cannot mutate
/// Supabase. Demo records exist only for the current local app session.
final studentDemoOrdersProvider =
    NotifierProvider<StudentDemoOrderStore, List<Order>>(
      StudentDemoOrderStore.new,
    );

class StudentDemoOrderStore extends Notifier<List<Order>> {
  int _nextOrderNumber = 1;

  @override
  List<Order> build() => const [];

  Order createOrder({
    required CartState cart,
    required String studentId,
    required String studentName,
  }) {
    if (cart.items.isEmpty || cart.activeShopId == null) {
      throw StateError('Add an item before starting demo checkout.');
    }
    if (cart.items.any(
      (line) =>
          line.item.shopId != cart.activeShopId ||
          !line.item.isAvailable ||
          line.quantity < 1 ||
          line.quantity > 99 ||
          !line.item.price.isFinite ||
          line.item.price < 0,
    )) {
      throw StateError('Review unavailable or invalid items in your cart.');
    }
    final shop = MockCampusRepository.instance.shops
        .where((candidate) => candidate.id == cart.activeShopId)
        .firstOrNull;
    if (shop == null) throw StateError('This demo shop is unavailable.');

    final orderNumber = _nextOrderNumber++;
    final order = Order(
      id: 'DEMO-${DateTime.now().millisecondsSinceEpoch}-$orderNumber',
      shopId: shop.id,
      shopName: shop.name,
      studentId: studentId,
      studentName: studentName,
      items: List.unmodifiable(cart.items),
      totalAmount: cart.grandTotal,
      status: OrderStatus.pendingAcceptance,
      createdAt: DateTime.now(),
      pickupToken: '',
      paymentStatus: 'demo',
      paymentMethod: 'demo_simulation',
    );
    state = [order, ...state];
    return order;
  }

  void reset() {
    state = const [];
    _nextOrderNumber = 1;
  }
}

/// Local fixture catalog with no Supabase client or mutation methods.
class StudentDemoRepository {
  const StudentDemoRepository();

  List<Shop> get shops =>
      List.unmodifiable(MockCampusRepository.instance.shops);

  List<MenuItem> menuForShop(String shopId) {
    if (!MockCampusRepository.instance.shops.any((shop) => shop.id == shopId)) {
      return const [];
    }
    return List.unmodifiable(
      MockCampusRepository.instance.getItemsForShop(shopId),
    );
  }
}
