import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/features/delivery/delivery_screen.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:kscos_canteen/shared/repositories/delivery_assignment_repository.dart';

void main() {
  testWidgets(
    'older refresh response cannot replace a newer partner snapshot',
    (tester) async {
      final repository = _RefreshRaceRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticatedUserSessionProvider.overrideWithValue(
              const AuthenticatedUserSession(
                userId: 'partner-1',
                email: 'partner@campus.test',
                fullName: 'Delivery Partner',
                role: UserRole.deliveryPartner,
                jwtToken: 'test',
              ),
            ),
            deliveryAssignmentRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(home: DeliveryScreen()),
        ),
      );
      expect(repository.profileRequests, hasLength(1));
      repository.profileRequests[0].complete(_partner('Initial snapshot'));
      await tester.pumpAndSettle();
      expect(find.text('Initial snapshot'), findsOneWidget);

      await tester.tap(find.byTooltip('Refresh assignments'));
      await tester.pump();
      await tester.tap(find.byTooltip('Refresh assignments'));
      await tester.pump();
      expect(repository.profileRequests, hasLength(3));

      repository.profileRequests[2].complete(_partner('Newest snapshot'));
      await tester.pumpAndSettle();
      expect(find.text('Newest snapshot'), findsOneWidget);

      repository.profileRequests[1].complete(_partner('Stale snapshot'));
      await tester.pumpAndSettle();
      expect(find.text('Newest snapshot'), findsOneWidget);
      expect(find.text('Stale snapshot'), findsNothing);
    },
  );

  testWidgets(
    'partner confirms acceptance before an offer leaves availability',
    (tester) async {
      final repository = LocalDeliveryAssignmentRepository(
        partners: const [
          DeliveryPartner(
            id: 'partner-1',
            displayName: 'Delivery Partner',
            isApproved: true,
            isAvailable: true,
          ),
        ],
        clock: () => DateTime.utc(2026, 12, 1, 10),
        idGenerator: () => 'assignment-1',
      );
      repository.setLocalShopOwner('owner-1', 'shop-1');
      await repository.createOffer(
        order: Order(
          id: 'order-1',
          shopId: 'shop-1',
          shopName: 'Campus Shop',
          studentId: 'student-1',
          studentName: 'Student',
          items: const [],
          totalAmount: 80,
          status: OrderStatus.readyForPickup,
          createdAt: DateTime.utc(2026, 12, 1, 9),
          pickupToken: '',
          isDelivery: true,
          deliveryLocation: 'Block A',
        ),
        actorId: 'owner-1',
        assignedShopId: 'shop-1',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticatedUserSessionProvider.overrideWithValue(
              const AuthenticatedUserSession(
                userId: 'partner-1',
                email: 'partner@campus.test',
                fullName: 'Delivery Partner',
                role: UserRole.deliveryPartner,
                jwtToken: 'test',
              ),
            ),
            deliveryAssignmentRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(home: DeliveryScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AVAILABLE JOBS'), findsOneWidget);
      await tester.tap(find.text('Accept job'));
      await tester.pumpAndSettle();
      expect(find.text('Accept delivery job?'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Keep available'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('AVAILABLE JOBS'), findsOneWidget);

      await tester.tap(find.text('Accept job'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Accept job'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('YOUR ASSIGNMENTS'), findsOneWidget);
      expect(find.text('shop-1 • Accepted'), findsOneWidget);
      expect(find.textContaining('accepted •'), findsOneWidget);
      expect(find.text('AVAILABLE JOBS'), findsOneWidget);
    },
  );
}

DeliveryPartner _partner(String name) => DeliveryPartner(
  id: 'partner-1',
  displayName: name,
  isApproved: true,
  isAvailable: true,
);

class _RefreshRaceRepository extends LocalDeliveryAssignmentRepository {
  _RefreshRaceRepository() : super(partners: [_partner('Repository partner')]);

  final List<Completer<DeliveryPartner>> profileRequests = [];

  @override
  Future<DeliveryPartner> getPartnerProfile(String partnerId) {
    final request = Completer<DeliveryPartner>();
    profileRequests.add(request);
    return request.future;
  }
}
