import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/core/motion/motion_tier.dart';
import 'package:kscos_canteen/core/services/haptics_service.dart';
import 'package:kscos_canteen/core/widgets/luxe_surface.dart';
import 'package:kscos_canteen/core/widgets/luxe_button.dart';
import 'package:kscos_canteen/core/widgets/luxe_card.dart';
import 'package:kscos_canteen/core/widgets/luxe_chip.dart';
import 'package:kscos_canteen/core/widgets/luxe_nav_bar.dart';

void main() {
  group('Milestone 1: Luxe Components & Motion Tier Tests', () {
    test('MotionTier properties and adaptive fallback test', () {
      expect(MotionTier.high.allowsShaders, isTrue);
      expect(MotionTier.high.allowsGyroTilt, isTrue);
      expect(MotionTier.balanced.allowsShaders, isFalse);
      expect(MotionTier.balanced.allowsSprings, isTrue);
      expect(MotionTier.lite.allowsSprings, isFalse);
      expect(MotionTier.lite.isLite, isTrue);

      final container = ProviderContainer();
      expect(
        container.read(effectiveMotionTierProvider),
        equals(MotionTier.high),
      );

      // Test jank downgrade
      container.read(motionPreferencesProvider.notifier).recordJankEvent();
      expect(
        container.read(effectiveMotionTierProvider),
        equals(MotionTier.balanced),
      );
    });

    test('HapticsService toggles gracefully', () async {
      HapticsService.isEnabled = true;
      await HapticsService.selectionClick();
      await HapticsService.lightImpact();
      await HapticsService.successBurst();

      HapticsService.isEnabled = false;
      await HapticsService.selectionClick();
      HapticsService.isEnabled = true;
    });

    testWidgets('LuxeSurface renders machined border and child', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LuxeSurface(child: Text('Machined Surface Test')),
          ),
        ),
      );

      expect(find.text('Machined Surface Test'), findsOneWidget);
      expect(find.byType(LuxeSurface), findsOneWidget);
    });

    testWidgets('LuxeButton tap and loading state', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LuxeButton(
              label: 'Order Food',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Order Food'), findsOneWidget);
      await tester.tap(find.byType(LuxeButton));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);

      // Loading state
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LuxeButton(
              label: 'Processing',
              isLoading: true,
              onPressed: null,
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('LuxeCard and LuxeChip interaction test', (tester) async {
      bool cardTapped = false;
      bool chipTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                LuxeCard(
                  onTap: () => cardTapped = true,
                  child: const Text('Card Content'),
                ),
                LuxeChip(
                  label: 'Pure Veg',
                  isSelected: true,
                  onTap: () => chipTapped = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
      expect(find.text('Pure Veg'), findsOneWidget);

      await tester.tap(find.text('Card Content'));
      await tester.pumpAndSettle();
      expect(cardTapped, isTrue);

      await tester.tap(find.text('Pure Veg'));
      await tester.pumpAndSettle();
      expect(chipTapped, isTrue);
    });

    testWidgets('LuxeNavBar items and tap callback', (tester) async {
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LuxeNavBar(
              currentIndex: 0,
              onTap: (index) => selected = index,
              cartItemCount: 3,
            ),
          ),
        ),
      );

      expect(find.text('Stalls'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(selected, equals(3));
    });
  });
}
