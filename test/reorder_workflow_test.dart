import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/features/orders/reorder_workflow.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/order.dart';

void main() {
  test('reorder uses current server price instead of the original amount', () {
    final order = _order([_line(price: 10)]);
    final current = _menu(price: 14.5);

    final plan = ReorderReviewPlan.fromOrder(order, [current]);

    expect(plan.lines.single.isEligible, isTrue);
    expect(plan.lines.single.currentItem!.price, 14.5);
    expect(plan.lines.single.original.item.price, 10);
  });

  test('identifies missing, sold-out, and cross-shop products', () {
    final order = _order([
      _line(id: 'missing'),
      _line(id: 'sold'),
      _line(id: 'cross'),
    ]);
    final plan = ReorderReviewPlan.fromOrder(order, [
      _menu(id: 'sold', available: false),
      _menu(id: 'cross', shopId: 'other-shop'),
    ]);

    expect(plan.lines[0].reason, ReorderUnavailableReason.missingProduct);
    expect(plan.lines[1].reason, ReorderUnavailableReason.soldOut);
    expect(plan.lines[2].reason, ReorderUnavailableReason.wrongShop);
  });

  test('rejects changed variants and invalid original quantities', () {
    final order = _order([
      _line(id: 'variant', option: 'Large'),
      _line(id: 'quantity', quantity: 100),
    ]);
    final plan = ReorderReviewPlan.fromOrder(order, [
      _menu(
        id: 'variant',
        options: {
          'sizes': ['Small', 'Medium'],
        },
      ),
      _menu(id: 'quantity'),
    ]);

    expect(plan.lines[0].reason, ReorderUnavailableReason.variantChanged);
    expect(plan.lines[1].reason, ReorderUnavailableReason.invalidQuantity);
  });

  test('accepts a currently offered selected variant', () {
    final order = _order([_line(option: 'Large')]);
    final plan = ReorderReviewPlan.fromOrder(order, [
      _menu(
        options: {
          'sizes': ['Small', 'Large'],
        },
      ),
    ]);

    expect(plan.lines.single.isEligible, isTrue);
  });

  test(
    'rejects invalid current pricing instead of making it cart eligible',
    () {
      final order = _order([_line()]);
      final plan = ReorderReviewPlan.fromOrder(order, [
        _menu(price: double.nan),
      ]);

      expect(plan.lines.single.reason, ReorderUnavailableReason.invalidPrice);
    },
  );
}

Order _order(List<CartItem> items) => Order(
  id: 'order-1',
  shopId: 'shop-a',
  shopName: 'Shop A',
  studentId: 'student-1',
  studentName: 'Student',
  items: items,
  totalAmount: 100,
  status: OrderStatus.completed,
  createdAt: DateTime.utc(2026),
  pickupToken: '',
);

CartItem _line({
  String id = 'product-1',
  double price = 10,
  String? option,
  int quantity = 2,
  String shopId = 'shop-a',
}) => CartItem(
  item: _menu(id: id, price: price, shopId: shopId),
  quantity: quantity,
  selectedOption: option,
);

MenuItem _menu({
  String id = 'product-1',
  double price = 12,
  String shopId = 'shop-a',
  bool available = true,
  Map<String, dynamic>? options,
}) => MenuItem(
  id: id,
  shopId: shopId,
  name: id,
  description: '',
  price: price,
  category: 'Food',
  imageUrl: '',
  isAvailable: available,
  customOptions: options,
);
