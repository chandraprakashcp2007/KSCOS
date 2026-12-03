import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/core/widgets/luxe_dialog.dart';
import 'package:kscos_canteen/core/widgets/luxe_text_field.dart';
import 'package:kscos_canteen/core/widgets/luxe_states.dart';

void main() {
  group('Luxe Component Suite Extension Tests', () {
    testWidgets('LuxeDialog renders title, message and primary button', (
      tester,
    ) async {
      bool actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LuxeDialog(
              title: 'Clear Cart?',
              message: 'Items from another stall will be removed.',
              primaryButtonLabel: 'Clear',
              onPrimaryPressed: () => actionTriggered = true,
            ),
          ),
        ),
      );

      expect(find.text('Clear Cart?'), findsOneWidget);
      expect(
        find.text('Items from another stall will be removed.'),
        findsOneWidget,
      );
      expect(find.text('Clear'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      expect(actionTriggered, isTrue);
    });

    testWidgets('LuxeTextField accepts user text input', (tester) async {
      String typedText = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LuxeTextField(
              hintText: 'Enter student ID',
              onChanged: (val) => typedText = val,
            ),
          ),
        ),
      );

      expect(find.text('Enter student ID'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'KIOT-2024-CS089');
      expect(typedText, equals('KIOT-2024-CS089'));
    });

    testWidgets('LuxeStates render loading, empty and error views', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                LuxeLoadingState(message: 'Fetching orders...'),
                LuxeEmptyState(
                  title: 'No Cart Items',
                  message: 'Select items to begin checkout.',
                ),
                LuxeErrorState(errorMessage: 'Connection failed'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Fetching orders...'), findsOneWidget);
      expect(find.text('No Cart Items'), findsOneWidget);
      expect(find.text('Connection failed'), findsOneWidget);
    });
  });
}
