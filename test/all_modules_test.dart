import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/features/admin/admin_dashboard_screen.dart';
import 'package:kscos_canteen/features/ai_assistant/ai_assistant_screen.dart';
import 'package:kscos_canteen/features/auth/role_selection_screen.dart';
import 'package:kscos_canteen/features/auth/login_screen.dart';
import 'package:kscos_canteen/features/cart/checkout_screen.dart';
import 'package:kscos_canteen/features/delivery/delivery_screen.dart';
import 'package:kscos_canteen/features/orders/order_tracking_screen.dart';
import 'package:kscos_canteen/features/owner/owner_dashboard_screen.dart';
import 'package:kscos_canteen/features/home/campus_rush_widget.dart';
import 'package:kscos_canteen/features/pos/pos_screen.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';

void main() {
  group('KSCOS Full Application Modules Integration Tests', () {
    testWidgets('RoleSelectionScreen renders all campus portals', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RoleSelectionScreen())),
      );

      expect(find.text('Select Campus Role'), findsOneWidget);
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Shop Owner'), findsOneWidget);
      expect(find.text('Staff'), findsOneWidget);
      expect(find.text('Part-Time Delivery Partner'), findsOneWidget);
      expect(find.text('ADMIN ACCESS'), findsOneWidget);
      expect(
        find.text(
          'Access Student, Delivery Partner, Staff, and Shop Owner portals.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('RoleLoginScreen renders role-specific sign-in experience', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RoleLoginScreen(targetRole: UserRole.student),
          ),
        ),
      );

      expect(find.text('STUDENT LOGIN'), findsOneWidget);
      expect(find.text('Student Sign In'), findsOneWidget);
      expect(find.text('AUTHENTICATE & ENTER'), findsOneWidget);
    });

    testWidgets(
      'AdminDashboardScreen requires an authenticated admin session',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: AdminDashboardScreen())),
        );
        expect(find.text('Admin access required'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('authenticated-admin-scope'),
            overrides: [
              authenticatedUserSessionProvider.overrideWithValue(
                const AuthenticatedUserSession(
                  userId: 'admin-1',
                  email: 'admin@campus.edu',
                  fullName: 'Admin',
                  role: UserRole.admin,
                  jwtToken: 'test-token',
                ),
              ),
            ],
            child: const MaterialApp(home: AdminDashboardScreen()),
          ),
        );

        expect(find.text('CENTRAL CAMPUS ADMIN'), findsOneWidget);
        expect(find.text('OVERVIEW & SHOPS'), findsOneWidget);
        expect(find.text('FEES & COUPONS'), findsOneWidget);
        expect(find.text('AUDIT & LOGS'), findsOneWidget);

        await tester.tap(find.text('FEES & COUPONS'));
        await tester.pumpAndSettle();
        expect(find.text('Delivery fee settings'), findsOneWidget);
        expect(find.text('Campus coupons'), findsOneWidget);
        expect(find.text('NOT CONNECTED'), findsNWidgets(2));
        expect(find.text('KIOT20'), findsNothing);
        expect(find.text('EXAMPRINT'), findsNothing);
        expect(find.text('JUICE10'), findsNothing);
      },
    );

    testWidgets('AiAssistantScreen answers natural language prompts', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: AiAssistantScreen())),
      );

      expect(find.text('CAMPUS ASSISTANT'), findsOneWidget);
      expect(
        find.textContaining('live prices and availability'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byType(TextField),
        'what is the weather today',
      );
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('what is the weather today'), findsOneWidget);
      expect(
        find.textContaining('Sign in to use KSCOS assistant features'),
        findsOneWidget,
      );
    });

    testWidgets('OwnerDashboardScreen renders only its assigned shop', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticatedUserSessionProvider.overrideWithValue(
              const AuthenticatedUserSession(
                userId: 'owner-1',
                email: 'owner@campus.edu',
                fullName: 'Owner',
                role: UserRole.shopOwner,
                assignedShopId: 'shop_main_food_court',
                jwtToken: 'test-token',
              ),
            ),
          ],
          child: const MaterialApp(home: OwnerDashboardScreen()),
        ),
      );

      expect(find.text('STALL OWNER & STAFF PORTAL'), findsOneWidget);
      expect(find.text('LIVE ORDERS & INBOX'), findsOneWidget);
      expect(find.text('CATALOG & STOCK'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('7 days'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);
      expect(find.text('Custom dates'), findsOneWidget);
    });

    testWidgets('PosBillingScreen renders counter POS layout', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticatedUserSessionProvider.overrideWithValue(
              const AuthenticatedUserSession(
                userId: 'owner-1',
                email: 'owner@kiot.ac.in',
                fullName: 'Owner',
                role: UserRole.shopOwner,
                assignedShopId: 'shop_main_food_court',
                jwtToken: 'test-token',
              ),
            ),
          ],
          child: const MaterialApp(home: PosBillingScreen()),
        ),
      );

      expect(find.text('COUNTER POS BILLING'), findsOneWidget);
      expect(find.text('COUNTER BILL'), findsOneWidget);
      expect(
        find.text(
          'Receipt preview only. POS transaction recording is not connected.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'CampusRushWidget reports that live queue data is unavailable',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: Scaffold(body: CampusRushWidget())),
          ),
        );

        expect(find.text('CAMPUS QUEUE UPDATES'), findsOneWidget);
        expect(
          find.text(
            'Live queue and preparation estimates are not connected yet.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Realtime'), findsNothing);
        expect(find.textContaining('12m queue'), findsNothing);
        expect(find.textContaining('4 Jobs'), findsNothing);
      },
    );

    testWidgets('DeliveryScreen does not show simulated jobs or earnings', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: DeliveryScreen())),
      );

      expect(find.text('DELIVERY PARTNER'), findsOneWidget);
      expect(find.text('Delivery service unavailable'), findsOneWidget);
      expect(find.textContaining('service is not configured'), findsOneWidget);
      expect(find.text('TODAY EARNINGS'), findsNothing);
      expect(find.text('CLAIM JOB NOW'), findsNothing);
    });

    testWidgets('OrderTrackingScreen does not seed a fake order or QR pass', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: OrderTrackingScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Campus Orders Yet'), findsOneWidget);
      expect(find.textContaining('ORD-98421'), findsNothing);
      expect(find.text('ENCRYPTED PICKUP PASS'), findsNothing);
    });

    testWidgets('CheckoutScreen renders empty or checkout items', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: CheckoutScreen())),
      );

      expect(find.text('Your Cart is Empty'), findsOneWidget);
    });
  });
}
