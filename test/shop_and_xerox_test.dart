import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kscos_canteen/features/shop/shop_detail_screen.dart';
import 'package:kscos_canteen/features/xerox/xerox_wizard_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Milestones 3 & 4: Shop Detail and Xerox Wizard Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });
    test('XeroxJobConfig price calculation logic', () {
      // 1. Base B&W single sided: 12 pages @ ₹2.0 = ₹24
      // Spiral binding = ₹25, Transparent cover = ₹12 => ₹61
      const config = XeroxJobConfig(
        fileName: 'sample.pdf',
        pageCount: 12,
        copies: 1,
        isColor: false,
        isBackToBack: false,
        binding: 'Spiral Comb Binding',
        lamination: 'Transparent Cover',
      );
      expect(config.perPageRate, equals(2.0));
      expect(config.printSubtotal, equals(24.0));
      expect(config.bindingCost, equals(25.0));
      expect(config.laminationCost, equals(12.0));
      expect(config.grandTotal, equals(61.0));

      // 2. Color back-to-back: ₹10.0 * 0.85 = ₹8.5/page
      final colorConfig = config.copyWith(isColor: true, isBackToBack: true);
      expect(colorConfig.perPageRate, equals(8.5));
    });

    test('Xerox page ranges are validated and priced by selected pages', () {
      const ranged = XeroxJobConfig(
        fileName: 'assignment.pdf',
        fileType: 'PDF',
        pageCount: 12,
        pageRangeStart: 3,
        pageRangeEnd: 5,
        copies: 2,
        binding: 'None',
        lamination: 'None',
      );
      expect(ranged.validationError, isNull);
      expect(ranged.selectedPageCount, 3);
      expect(ranged.printSubtotal, 12);

      const outsideDocument = XeroxJobConfig(
        pageCount: 12,
        pageRangeStart: 3,
        pageRangeEnd: 13,
      );
      expect(outsideDocument.validationError, isNotNull);
      expect(outsideDocument.printSubtotal, 0);

      const invalidCopies = XeroxJobConfig(copies: 0);
      expect(invalidCopies.validationError, isNotNull);
      expect(invalidCopies.printSubtotal, 0);

      const unsupportedDocument = XeroxJobConfig(
        fileName: 'sample.docx',
        fileType: 'DOCX',
        pageCount: 2,
      );
      expect(unsupportedDocument.validationError, contains('PDF and image'));
    });

    testWidgets('XeroxWizardScreen renders and updates options', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: XeroxWizardScreen())),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('XEROX PRINTING WIZARD'), findsOneWidget);
      expect(find.text('PAPER SIZE & WEIGHT (GSM)'), findsOneWidget);
      expect(find.text('SUBMIT PRINT JOB'), findsOneWidget);

      expect(find.text('No PDF selected'), findsOneWidget);
      expect(find.textContaining('4.2 MB'), findsNothing);

      // Tap Full Color Laser
      await tester.tap(find.text('Full Color Laser'), warnIfMissed: false);
      await tester.pump();

      // Tap 80 GSM
      await tester.tap(find.text('80 GSM (Executive)'), warnIfMissed: false);
      await tester.pump();

      // No local placeholder may be added as a successful order.
      await tester.tap(find.text('SUBMIT PRINT JOB'), warnIfMissed: false);
      await tester.pump();
      expect(find.textContaining('Select a document'), findsNWidgets(2));
    });

    testWidgets('ShopDetailScreen renders all 5 stalls without crash', (
      tester,
    ) async {
      // Test Main Food Court
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ShopDetailScreen(shopId: 'shop_main_food_court'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Main Food Court'), findsWidgets);
      expect(find.text('Pure Veg'), findsOneWidget);

      // Test B-Block Food Court.
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ShopDetailScreen(shopId: 'shop_b_block_food_court'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('B Block Food Court'), findsWidgets);
      expect(find.text('Schezwan Veg Fried Rice'), findsOneWidget);

      // Test Xerox Centre (shows wizard promo)
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ShopDetailScreen(shopId: 'shop_xerox_centre'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Xerox & Digital Printing'), findsWidgets);
      expect(find.text('Open Xerox Configuration Wizard'), findsOneWidget);

      // Test Juice Shop
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ShopDetailScreen(shopId: 'shop_juice_shop')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Fresh Juice & Shake Bar'), findsWidgets);

      // Test Stationery Shop
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ShopDetailScreen(shopId: 'shop_stationery_shop'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('KIOT Central Stationery'), findsWidgets);
    });

    testWidgets('unknown shop never falls through to another shop', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ShopDetailScreen(shopId: 'shop_removed_from_server'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Shop unavailable'), findsOneWidget);
      expect(
        find.text(
          'This shop is no longer available. Refresh the shop list and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Main Food Court'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('ShopDetailScreen search and filter interaction', (
      tester,
    ) async {
      final container = ProviderContainer();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ShopDetailScreen(shopId: 'shop_main_food_court'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Search for "Parotta"
      await tester.enterText(find.byType(TextField), 'Parotta');
      await tester.pump();
      expect(find.text('Special Chilli Parotta'), findsOneWidget);

      // Tap Veg filter
      await tester.tap(find.text('Pure Veg'));
      await tester.pump();
    });
  });
}
