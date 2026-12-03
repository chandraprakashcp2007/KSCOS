import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/services/server_validation_service.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/core/services/hardware_services.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:kscos_canteen/shared/repositories/mock_campus_repository.dart';

void main() {
  group('Production Readiness & Server Validation Engine Tests', () {
    final validationService = ServerValidationService();
    final authService = SupabaseAuthService();
    final printerService = ThermalPrinterService();

    test('ServerValidationService validates pricing, delivery fee & discount correctly', () {
      final items = [
        CartItem(
          item: MockCampusRepository.instance.menuItems[0],
          quantity: 2,
        ), // Chilli Parotta: 2 x 65 = 130
      ];

      final result = validationService.validateAndCalculateOrder(
        items: items,
        couponCode: 'KIOT20',
        shopId: 'shop_main_food_court',
        idempotencyKey: 'tx_req_89412',
      );

      expect(result.isValid, isTrue);
      expect(result.validatedSubtotal, equals(130.0));
      expect(result.validatedDeliveryFee, equals(15.0));
      expect(result.validatedDiscount, equals(20.0));
      expect(result.validatedGrandTotal, equals(125.0)); // 130 + 15 - 20 = 125
    });

    test('ServerValidationService rejects duplicate order submission (Idempotency)', () {
      final items = [
        CartItem(item: MockCampusRepository.instance.menuItems[0], quantity: 1),
      ];

      const key = 'tx_req_unique_9912';

      // First submission passes
      final res1 = validationService.validateAndCalculateOrder(
        items: items,
        couponCode: null,
        shopId: 'shop_main_food_court',
        idempotencyKey: key,
      );
      expect(res1.isValid, isTrue);

      // Duplicate submission with same key is rejected
      final res2 = validationService.validateAndCalculateOrder(
        items: items,
        couponCode: null,
        shopId: 'shop_main_food_court',
        idempotencyKey: key,
      );
      expect(res2.isValid, isFalse);
      expect(
        res2.errorMessage,
        contains('Duplicate order submission detected'),
      );
    });

    test(
      'ServerValidationService rejects cross-stall items in single order',
      () {
        final items = [
          CartItem(
            item: MockCampusRepository.instance.menuItems[0],
            quantity: 1,
          ), // Main Food Court
          CartItem(
            item: MockCampusRepository.instance.menuItems[5],
            quantity: 1,
          ), // B Block Food Court
        ];

        final result = validationService.validateAndCalculateOrder(
          items: items,
          couponCode: null,
          shopId: 'shop_main_food_court',
          idempotencyKey: 'tx_req_cross_stall_1',
        );

        expect(result.isValid, isFalse);
        expect(result.errorMessage, contains('Cross-stall items detected'));
      },
    );

    test(
      'SupabaseAuthService grants no portal access before backend sign-in',
      () {
        expect(authService.currentSession.isAuthenticated, isFalse);
        for (final role in UserRole.values) {
          expect(authService.hasRolePermission(role), isFalse);
        }
      },
    );

    test('ThermalPrinterService generates ESC/POS bytes stream', () {
      final shop = MockCampusRepository.instance.shops[0];
      final items = [
        CartItem(item: MockCampusRepository.instance.menuItems[0], quantity: 2),
      ];

      final bytes = printerService.generateEscPosReceiptBytes(
        shop: shop,
        items: items,
        grandTotal: 145.0,
        referenceId: 'POS-TEST-8812',
      );

      expect(bytes.isNotEmpty, isTrue);
      expect(bytes.length, greaterThan(50));
    });
  });
}
