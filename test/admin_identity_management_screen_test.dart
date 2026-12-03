import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/features/admin/admin_identity_management_screen.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:kscos_canteen/shared/repositories/admin_identity_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const adminSession = AuthenticatedUserSession(
    userId: 'admin-id',
    email: 'admin@kiot.ac.in',
    fullName: 'Campus Admin',
    role: UserRole.admin,
    jwtToken: 'admin-token',
  );

  Future<void> pumpScreen(
    WidgetTester tester,
    _FakeAdminIdentityRepository repository,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(adminSession),
          adminIdentityRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: AdminIdentityManagementScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'rejects an external owner email before calling invitation service',
    (tester) async {
      final repository = _FakeAdminIdentityRepository();
      await pumpScreen(tester, repository);

      await tester.enterText(find.byType(TextField).at(0), 'Campus Owner');
      await tester.enterText(find.byType(TextField).at(1), 'owner@gmail.com');
      await tester.tap(find.text('SEND OWNER INVITATION'));
      await tester.pumpAndSettle();

      expect(repository.invitationCalls, 0);
      expect(
        find.text('Use a valid @kiot.ac.in email address.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('shows server-confirmed owner invitation status', (tester) async {
    final repository = _FakeAdminIdentityRepository();
    await pumpScreen(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'Campus Owner');
    await tester.enterText(find.byType(TextField).at(1), 'owner@kiot.ac.in');
    await tester.tap(find.text('SEND OWNER INVITATION'));
    await tester.pumpAndSettle();

    expect(repository.invitationCalls, 1);
    expect(find.textContaining('Status: invitation pending'), findsOneWidget);
  });

  testWidgets('a retry reports an existing owner without sending a duplicate', (
    tester,
  ) async {
    final repository = _FakeAdminIdentityRepository()
      ..inviteAlreadyExists = true;
    await pumpScreen(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'Campus Owner');
    await tester.enterText(find.byType(TextField).at(1), 'owner@kiot.ac.in');
    await tester.tap(find.text('SEND OWNER INVITATION'));
    await tester.pumpAndSettle();

    expect(repository.invitationCalls, 1);
    expect(
      find.textContaining('No duplicate invitation was sent'),
      findsOneWidget,
    );
  });

  testWidgets('partner approval requires confirmation and server response', (
    tester,
  ) async {
    final repository = _FakeAdminIdentityRepository();
    await pumpScreen(tester, repository);

    await tester.scrollUntilVisible(
      find.text('Delivery partner approvals'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('APPROVE'));
    await tester.pumpAndSettle();
    expect(repository.approvalCalls, 0);
    await tester.tap(find.text('Approve').last);
    await tester.pumpAndSettle();

    expect(repository.approvalCalls, 1);
    expect(repository.lastApproval, isTrue);
    await tester.scrollUntilVisible(
      find.text('Approved'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Approved'), findsOneWidget);
  });

  testWidgets('unverified partner cannot be approved from the admin UI', (
    tester,
  ) async {
    final repository = _FakeAdminIdentityRepository()..partnerVerified = false;
    await pumpScreen(tester, repository);
    await tester.scrollUntilVisible(
      find.text('Delivery partner approvals'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Email unverified'), findsOneWidget);
    expect(find.text('APPROVE'), findsNothing);
    expect(repository.approvalCalls, 0);
  });

  testWidgets('failed partner approval does not update the shown status', (
    tester,
  ) async {
    final repository = _FakeAdminIdentityRepository()
      ..approvalError = StateError('Approval service unavailable');
    await pumpScreen(tester, repository);

    await tester.scrollUntilVisible(
      find.text('Delivery partner approvals'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('APPROVE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve').last);
    await tester.pumpAndSettle();

    expect(repository.approvalCalls, 1);
    await tester.scrollUntilVisible(
      find.text('Not approved'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Not approved'), findsOneWidget);
    expect(find.text('Approval service unavailable'), findsOneWidget);
  });
}

class _FakeAdminIdentityRepository implements AdminIdentityRepository {
  int invitationCalls = 0;
  bool inviteAlreadyExists = false;
  int approvalCalls = 0;
  bool? lastApproval;
  bool partnerApproved = false;
  bool partnerVerified = true;
  Object? approvalError;

  @override
  Future<List<IdentityShop>> listShops() async => const [
    IdentityShop(id: 'shop-xerox', name: 'Xerox & Digital Printing'),
  ];

  @override
  Future<List<ManagedOwner>> listOwners() async => const [];

  @override
  Future<List<ManagedDeliveryPartner>> listDeliveryPartners() async => [
    ManagedDeliveryPartner(
      id: 'partner-id',
      fullName: 'Verified Partner',
      email: 'partner@kiot.ac.in',
      isEmailVerified: partnerVerified,
      isApproved: partnerApproved,
      isAvailable: false,
      createdAt: null,
    ),
  ];

  @override
  Future<ManagedOwner> inviteOwner(OwnerInvitationDraft draft) async {
    invitationCalls++;
    return ManagedOwner(
      id: 'owner-id',
      fullName: draft.fullName,
      email: draft.email,
      shopId: draft.shopId,
      isEmailVerified: false,
      createdAt: null,
      wasAlreadyProvisioned: inviteAlreadyExists,
    );
  }

  @override
  Future<bool> setDeliveryPartnerApproval({
    required String partnerId,
    required bool approved,
  }) async {
    approvalCalls++;
    if (approvalError case final error?) throw error;
    lastApproval = approved;
    partnerApproved = approved;
    return true;
  }
}
