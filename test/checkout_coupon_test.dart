import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/features/cart/checkout_screen.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/providers/campus_providers.dart';

void main() {
  testWidgets('coupon entry never discounts the client checkout estimate', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(cartProvider.notifier)
        .addItem(
          const MenuItem(
            id: 'coffee-1',
            shopId: 'shop-main',
            name: 'Coffee',
            description: '',
            price: 100,
            category: 'Drinks',
            imageUrl: '',
          ),
          'Main Food Court',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CheckoutScreen()),
      ),
    );
    await tester.pump();

    final couponField = find.byType(TextField);
    await tester.ensureVisible(couponField);
    await tester.enterText(couponField, 'KIOT20');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final applyButton = find.text('APPLY');
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('will be validated by the server'),
      findsOneWidget,
    );
    expect(find.textContaining('₹20 discount unlocked'), findsNothing);
    expect(find.text('Promo Coupon Discount'), findsNothing);
    expect(find.text('₹115'), findsOneWidget);
  });
}
