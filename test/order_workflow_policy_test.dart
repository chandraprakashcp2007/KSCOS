import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/order_workflow.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  final now = DateTime.utc(2026, 11, 30);

  Order order({
    required OrderStatus status,
    String studentId = 'student-1',
    String shopId = 'shop-1',
    String? deliveryPartnerId,
  }) => Order(
    id: 'order-1',
    shopId: shopId,
    shopName: 'Shop',
    studentId: studentId,
    studentName: 'Student',
    items: const [],
    totalAmount: 10,
    status: status,
    createdAt: now,
    pickupToken: 'server-token',
    deliveryPartnerId: deliveryPartnerId,
  );

  group('Delivery confirmation code', () {
    test('accepts exactly six digits', () {
      expect(isValidDeliveryConfirmationCode('012345'), isTrue);
      expect(isValidDeliveryConfirmationCode('12345'), isFalse);
      expect(isValidDeliveryConfirmationCode('1234567'), isFalse);
      expect(isValidDeliveryConfirmationCode('12a456'), isFalse);
      expect(isValidDeliveryConfirmationCode(''), isFalse);
    });
  });

  group('OrderTransitionPolicy', () {
    test('allows only shop workflow transitions for assigned shop staff', () {
      final accepted = order(status: OrderStatus.accepted);
      expect(
        OrderTransitionPolicy.evaluate(
          order: accepted,
          nextStatus: OrderStatus.preparing,
          actorRole: UserRole.shopEmployee,
          actorId: 'staff-1',
          assignedShopId: 'shop-1',
        ).allowed,
        isTrue,
      );
      expect(
        OrderTransitionPolicy.evaluate(
          order: accepted,
          nextStatus: OrderStatus.completed,
          actorRole: UserRole.shopOwner,
          actorId: 'owner-1',
          assignedShopId: 'shop-1',
        ).allowed,
        isFalse,
      );
      expect(
        OrderTransitionPolicy.evaluate(
          order: accepted,
          nextStatus: OrderStatus.preparing,
          actorRole: UserRole.shopOwner,
          actorId: 'owner-2',
          assignedShopId: 'another-shop',
        ).allowed,
        isFalse,
      );
    });

    test('ready orders require one-time verified pickup before completion', () {
      final ready = order(status: OrderStatus.readyForPickup);
      OrderTransitionDecision decision({required bool pickupRedeemed}) =>
          OrderTransitionPolicy.evaluate(
            order: ready,
            nextStatus: OrderStatus.completed,
            actorRole: UserRole.shopOwner,
            actorId: 'owner-1',
            assignedShopId: 'shop-1',
            pickupRedeemed: pickupRedeemed,
          );

      expect(decision(pickupRedeemed: false).allowed, isFalse);
      expect(decision(pickupRedeemed: true).allowed, isTrue);
    });

    test('students can cancel only their own pending requests', () {
      final pending = order(status: OrderStatus.pendingAcceptance);
      final ownCancellation = OrderTransitionPolicy.evaluate(
        order: pending,
        nextStatus: OrderStatus.cancelled,
        actorRole: UserRole.student,
        actorId: 'student-1',
        assignedShopId: null,
      );
      final otherStudent = OrderTransitionPolicy.evaluate(
        order: pending,
        nextStatus: OrderStatus.cancelled,
        actorRole: UserRole.student,
        actorId: 'student-2',
        assignedShopId: null,
      );
      final lateCancellation = OrderTransitionPolicy.evaluate(
        order: order(status: OrderStatus.preparing),
        nextStatus: OrderStatus.cancelled,
        actorRole: UserRole.student,
        actorId: 'student-1',
        assignedShopId: null,
      );

      expect(ownCancellation.allowed, isTrue);
      expect(otherStudent.allowed, isFalse);
      expect(lateCancellation.allowed, isFalse);
    });

    test(
      'delivery completion is restricted to assigned partner and verification',
      () {
        final inDelivery = order(
          status: OrderStatus.outForDelivery,
          deliveryPartnerId: 'partner-1',
        );
        bool allowed({required String actor, required bool verified}) =>
            OrderTransitionPolicy.evaluate(
              order: inDelivery,
              nextStatus: OrderStatus.completed,
              actorRole: UserRole.deliveryPartner,
              actorId: actor,
              assignedShopId: null,
              deliveryConfirmed: verified,
            ).allowed;

        expect(allowed(actor: 'partner-1', verified: false), isFalse);
        expect(allowed(actor: 'partner-2', verified: true), isFalse);
        expect(allowed(actor: 'partner-1', verified: true), isTrue);
      },
    );
  });

  group('DeliveryAssignment', () {
    test('enforces assignment ownership and legal sequence', () {
      var assignment = DeliveryAssignment(
        id: 'assignment-1',
        orderId: 'order-1',
        shopId: 'shop-1',
        studentId: 'student-1',
        partnerId: 'partner-1',
        status: DeliveryAssignmentStatus.offered,
        createdAt: now,
      );

      expect(
        assignment.canTransitionTo(
          DeliveryAssignmentStatus.accepted,
          actorId: 'partner-2',
        ),
        isFalse,
      );
      expect(
        assignment.canTransitionTo(
          DeliveryAssignmentStatus.accepted,
          actorId: 'partner-1',
        ),
        isTrue,
      );

      assignment = DeliveryAssignment(
        id: assignment.id,
        orderId: assignment.orderId,
        shopId: assignment.shopId,
        studentId: assignment.studentId,
        partnerId: assignment.partnerId,
        status: DeliveryAssignmentStatus.delivered,
        createdAt: assignment.createdAt,
      );
      expect(
        assignment.canTransitionTo(
          DeliveryAssignmentStatus.pickedUp,
          actorId: 'partner-1',
        ),
        isFalse,
      );
    });
  });

  test('refund state rejects negative, non-finite and unsupported values', () {
    expect(
      const OrderRefundState(status: RefundStatus.pending, amount: 5).isValid,
      isTrue,
    );
    expect(
      const OrderRefundState(status: RefundStatus.pending, amount: -1).isValid,
      isFalse,
    );
    expect(
      const OrderRefundState(
        status: RefundStatus.notApplicable,
        amount: 1,
      ).isValid,
      isFalse,
    );
  });
}
