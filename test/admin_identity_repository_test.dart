import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/repositories/admin_identity_repository.dart';

void main() {
  group('OwnerInvitationDraft', () {
    test('normalizes KIOT email and trims name and shop', () {
      const draft = OwnerInvitationDraft(
        fullName: '  Campus Owner  ',
        email: ' OWNER+food@KIOT.AC.IN ',
        shopId: ' shop_main ',
      );

      expect(draft.validationMessage, isNull);
      expect(draft.toJson(), {
        'fullName': 'Campus Owner',
        'email': 'owner+food@kiot.ac.in',
        'shopId': 'shop_main',
      });
    });

    test(
      'rejects invalid names, non-KIOT domains, subdomains, and missing shop',
      () {
        expect(
          const OwnerInvitationDraft(
            fullName: 'A',
            email: 'owner@kiot.ac.in',
            shopId: 'shop',
          ).validationMessage,
          isNotNull,
        );
        for (final email in [
          'owner@gmail.com',
          'owner@sub.kiot.ac.in',
          'owner@kiot.ac.in.example.com',
          '.owner@kiot.ac.in',
        ]) {
          expect(
            OwnerInvitationDraft(
              fullName: 'Campus Owner',
              email: email,
              shopId: 'shop',
            ).validationMessage,
            isNotNull,
            reason: email,
          );
        }
        expect(
          const OwnerInvitationDraft(
            fullName: 'Campus Owner',
            email: 'owner@kiot.ac.in',
            shopId: '',
          ).validationMessage,
          contains('shop'),
        );
      },
    );
  });

  group('server identity records', () {
    test('maps invitation verification state to explicit owner status', () {
      final pending = ManagedOwner.fromJson({
        'id': 'owner-pending',
        'full_name': 'Campus Owner',
        'email': 'owner@kiot.ac.in',
        'assigned_shop_id': 'shop_main',
        'created_at': '2026-12-02T10:00:00Z',
        'email_confirmed_at': null,
      });
      final active = ManagedOwner.fromJson({
        'id': 'owner-active',
        'full_name': 'Another Owner',
        'email': 'another@kiot.ac.in',
        'assigned_shop_id': 'shop_xerox',
        'created_at': '2026-12-02T10:00:00Z',
        'email_confirmed_at': '2026-12-02T10:10:00Z',
      });

      expect(pending.status, 'Invitation pending');
      expect(active.status, 'Active');
      expect(pending.shopId, 'shop_main');
    });

    test('does not interpret unverified delivery profiles as approvable', () {
      final partner = ManagedDeliveryPartner.fromJson({
        'id': 'partner-1',
        'full_name': 'Partner',
        'email': 'partner@kiot.ac.in',
        'email_confirmed_at': null,
        'is_approved': true,
        'is_available': true,
        'created_at': '2026-12-02T10:00:00Z',
      });

      expect(partner.isEmailVerified, isFalse);
      expect(partner.isApproved, isTrue);
      expect(partner.isAvailable, isTrue);
    });

    test(
      'rejects malformed server identities rather than fabricating records',
      () {
        expect(
          () => ManagedOwner.fromJson({
            'id': 'missing-name',
            'email': 'owner@kiot.ac.in',
          }),
          throwsFormatException,
        );
        expect(
          () => IdentityShop.fromJson({'id': '', 'name': 'Shop'}),
          throwsFormatException,
        );
      },
    );
  });
}
