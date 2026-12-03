import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/order_refund_workflow.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

Order sample({
  OrderStatus status = OrderStatus.completed,
  String paymentStatus = 'paid',
  String paymentMethod = 'cash_at_pickup',
  RefundStatus refundStatus = RefundStatus.notApplicable,
}) => Order(
  id: 'order-1',
  shopId: 'shop-1',
  shopName: 'Shop',
  studentId: 'student-1',
  studentName: 'Student',
  items: const [],
  totalAmount: 100,
  status: status,
  createdAt: DateTime.utc(2026, 12, 1),
  pickupToken: '',
  paymentStatus: paymentStatus,
  paymentMethod: paymentMethod,
  refundStatus: refundStatus,
);

void main() {
  test('refund request requires own paid completed order and valid amount', () {
    RefundDecision request(
      Order order, {
      String actor = 'student-1',
      double amount = 50,
    }) => OrderRefundWorkflow.canRequest(
      order: order,
      actorId: actor,
      actorRole: UserRole.student,
      requestedAmount: amount,
    );

    expect(request(sample()).allowed, isTrue);
    expect(request(sample(), actor: 'student-2').allowed, isFalse);
    expect(request(sample(paymentStatus: 'pending')).allowed, isFalse);
    expect(request(sample(status: OrderStatus.preparing)).allowed, isFalse);
    expect(request(sample(), amount: 101).allowed, isFalse);
    expect(
      request(sample(refundStatus: RefundStatus.pending)).allowed,
      isFalse,
    );
  });

  test('shop refund processing requires assigned shop and cash hand-back', () {
    RefundDecision resolve({
      UserRole role = UserRole.shopOwner,
      String shop = 'shop-1',
      bool cashReturned = false,
      RefundStatus next = RefundStatus.processed,
    }) => OrderRefundWorkflow.canResolve(
      order: sample(refundStatus: RefundStatus.pending),
      actorId: 'owner-1',
      actorRole: role,
      assignedShopId: shop,
      nextStatus: next,
      amount: 100,
      cashRefundHandedBack: cashReturned,
    );

    expect(resolve().allowed, isFalse);
    expect(resolve(cashReturned: true).allowed, isTrue);
    expect(resolve(shop: 'other-shop', cashReturned: true).allowed, isFalse);
    expect(
      resolve(role: UserRole.student, cashReturned: true).allowed,
      isFalse,
    );
  });

  test('online refund requires gateway confirmation', () {
    RefundDecision resolve(bool providerConfirmed) =>
        OrderRefundWorkflow.canResolve(
          order: sample(
            paymentMethod: 'online',
            refundStatus: RefundStatus.pending,
          ),
          actorId: 'admin-1',
          actorRole: UserRole.admin,
          assignedShopId: null,
          nextStatus: RefundStatus.processed,
          amount: 25,
          paymentProviderConfirmed: providerConfirmed,
        );

    expect(resolve(false).allowed, isFalse);
    expect(resolve(true).allowed, isTrue);
  });
}
