import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/order_workflow.dart';
import 'package:kscos_canteen/shared/repositories/delivery_assignment_repository.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1);

  Order deliveryOrder({
    String id = 'order-1',
    String shopId = 'shop-1',
    String studentId = 'student-1',
    OrderStatus status = OrderStatus.readyForPickup,
    bool isDelivery = true,
  }) => Order(
    id: id,
    shopId: shopId,
    shopName: 'Campus Food Court',
    studentId: studentId,
    studentName: 'Student',
    items: const <CartItem>[],
    totalAmount: 50,
    status: status,
    createdAt: now,
    pickupToken: 'unused',
    isDelivery: isDelivery,
  );

  late LocalDeliveryAssignmentRepository repository;
  var sequence = 0;
  setUp(() {
    sequence = 0;
    repository = LocalDeliveryAssignmentRepository(
      partners: const [
        DeliveryPartner(
          id: 'partner-1',
          displayName: 'Partner One',
          isApproved: true,
          isAvailable: true,
        ),
        DeliveryPartner(
          id: 'partner-2',
          displayName: 'Partner Two',
          isApproved: true,
          isAvailable: true,
        ),
        DeliveryPartner(
          id: 'partner-offline',
          displayName: 'Offline Partner',
          isApproved: true,
          isAvailable: false,
        ),
        DeliveryPartner(
          id: 'partner-pending',
          displayName: 'Pending Partner',
          isApproved: false,
          isAvailable: true,
        ),
      ],
      clock: () => now,
      idGenerator: () => 'assignment-${++sequence}',
      deliveryCodeGenerator: () => '123456',
    );
    repository.setLocalShopOwner('owner-1', 'shop-1');
  });

  Future<DeliveryAssignment> offer([Order? order]) => repository.createOffer(
    order: order ?? deliveryOrder(),
    actorId: 'owner-1',
    assignedShopId: 'shop-1',
  );

  test('rejects non-delivery, wrong-shop and unauthorized offers', () async {
    await expectLater(
      offer(deliveryOrder(isDelivery: false)),
      throwsStateError,
    );
    await expectLater(
      repository.createOffer(
        order: deliveryOrder(shopId: 'shop-2'),
        actorId: 'owner-1',
        assignedShopId: 'shop-1',
      ),
      throwsStateError,
    );
    await expectLater(
      repository.createOffer(
        order: deliveryOrder(),
        actorId: 'other-owner',
        assignedShopId: 'shop-1',
      ),
      throwsStateError,
    );
    await expectLater(
      offer(deliveryOrder(status: OrderStatus.preparing)),
      throwsStateError,
    );
  });

  test('prevents duplicate offers for the same active order', () async {
    await offer();
    await expectLater(offer(), throwsStateError);
  });

  test(
    'cancelled assignment is safely reopened with the same order identity',
    () async {
      final assignment = await offer();
      await repository.cancel(
        assignmentId: assignment.id,
        actorId: 'owner-1',
        assignedShopId: 'shop-1',
      );
      final reopened = await offer();
      expect(reopened.id, assignment.id);
      expect(reopened.status, DeliveryAssignmentStatus.offered);
      expect(reopened.history.last.action, 'reoffered');
      expect(
        await repository.findForStudentOrder(
          studentId: 'student-1',
          orderId: 'order-1',
        ),
        reopened,
      );
    },
  );

  test('availability and approval are required before accepting', () async {
    final assignment = await offer();
    await expectLater(
      repository.accept(
        assignmentId: assignment.id,
        partnerId: 'partner-offline',
      ),
      throwsStateError,
    );
    await expectLater(
      repository.accept(
        assignmentId: assignment.id,
        partnerId: 'partner-pending',
      ),
      throwsStateError,
    );

    await repository.setAvailability(
      partnerId: 'partner-offline',
      available: true,
    );
    final accepted = await repository.accept(
      assignmentId: assignment.id,
      partnerId: 'partner-offline',
    );
    expect(accepted.status, DeliveryAssignmentStatus.accepted);
  });

  test('only one concurrent partner can claim an offer', () async {
    final assignment = await offer();
    final results = await Future.wait([
      repository
          .accept(assignmentId: assignment.id, partnerId: 'partner-1')
          .then<Object?>((value) => value, onError: (Object error) => error),
      repository
          .accept(assignmentId: assignment.id, partnerId: 'partner-2')
          .then<Object?>((value) => value, onError: (Object error) => error),
    ]);
    expect(results.whereType<DeliveryAssignment>(), hasLength(1));
    expect(results.whereType<StateError>(), hasLength(1));
  });

  test('shop listing is scoped to its owner', () async {
    await offer();
    await expectLater(
      repository.listForShop(shopId: 'shop-1', actorId: 'other-owner'),
      throwsStateError,
    );
    expect(
      await repository.listForShop(shopId: 'shop-1', actorId: 'owner-1'),
      hasLength(1),
    );
  });

  test(
    'partner decline hides offer only for that partner and records history',
    () async {
      final assignment = await offer();
      final declined = await repository.reject(
        assignmentId: assignment.id,
        partnerId: 'partner-1',
        reason: 'Busy',
      );
      expect(declined.status, DeliveryAssignmentStatus.offered);
      expect(declined.history.last.action, 'declined');
      expect(await repository.listAvailableJobs('partner-1'), isEmpty);
      expect(await repository.listAvailableJobs('partner-2'), hasLength(1));
    },
  );

  test(
    'pickup and delivery require assignment, order and confirmation code',
    () async {
      final assignment = await offer();
      await expectLater(
        repository.confirmPickup(
          assignmentId: assignment.id,
          partnerId: 'partner-1',
        ),
        throwsStateError,
      );

      await repository.accept(
        assignmentId: assignment.id,
        partnerId: 'partner-1',
      );
      final pickedUp = await repository.confirmPickup(
        assignmentId: assignment.id,
        partnerId: 'partner-1',
      );
      expect(pickedUp.status, DeliveryAssignmentStatus.pickedUp);
      await expectLater(
        repository.confirmDelivery(
          assignmentId: assignment.id,
          partnerId: 'partner-1',
          confirmationCode: '000000',
        ),
        throwsStateError,
      );
      final delivered = await repository.confirmDelivery(
        assignmentId: assignment.id,
        partnerId: 'partner-1',
        confirmationCode: '123456',
      );
      expect(delivered.status, DeliveryAssignmentStatus.delivered);
      expect(delivered.history.map((event) => event.action), [
        'offered',
        'accepted',
        'picked_up',
        'delivered',
      ]);
      expect(
        await repository.findForStudentOrder(
          studentId: 'student-1',
          orderId: 'order-1',
        ),
        delivered,
      );
    },
  );

  test('shop can reassign before pickup but not after pickup', () async {
    final assignment = await offer();
    await repository.accept(
      assignmentId: assignment.id,
      partnerId: 'partner-1',
    );
    final reassigned = await repository.reassign(
      assignmentId: assignment.id,
      actorId: 'owner-1',
      assignedShopId: 'shop-1',
    );
    expect(reassigned.status, DeliveryAssignmentStatus.offered);
    expect(reassigned.partnerId, isNull);
    expect(reassigned.history.last.action, 'reassigned');

    await repository.accept(
      assignmentId: assignment.id,
      partnerId: 'partner-2',
    );
    await repository.confirmPickup(
      assignmentId: assignment.id,
      partnerId: 'partner-2',
    );
    await expectLater(
      repository.reassign(
        assignmentId: assignment.id,
        actorId: 'owner-1',
        assignedShopId: 'shop-1',
      ),
      throwsStateError,
    );
    await expectLater(
      repository.reassign(
        assignmentId: assignment.id,
        actorId: 'owner-1',
        assignedShopId: 'shop-2',
      ),
      throwsStateError,
    );
  });

  test('assignment serialization preserves workflow history', () async {
    var assignment = await offer();
    assignment = await repository.accept(
      assignmentId: assignment.id,
      partnerId: 'partner-1',
    );
    final restored = DeliveryAssignment.fromMap(assignment.toMap());
    expect(restored.id, assignment.id);
    expect(restored.history.map((event) => event.action), [
      'offered',
      'accepted',
    ]);
    expect(restored.acceptedAt?.toUtc(), now);
  });
}
