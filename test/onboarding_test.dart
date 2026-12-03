import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/core/services/app_preferences_service.dart';
import 'package:kscos_canteen/features/onboarding/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding walkthrough render and navigation test', (
    tester,
  ) async {
    final prefsService = AppPreferencesService();
    bool completed = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesServiceProvider.overrideWithValue(prefsService),
        ],
        child: MaterialApp(
          home: OnboardingScreen(onComplete: () => completed = true),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify first page elements
    expect(find.text('Campus Dining Redefined'), findsOneWidget);
    expect(find.text('INSTANT STALLS'), findsOneWidget);
    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('CONTINUE'), findsOneWidget);

    // Tap Continue to go to page 2
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    expect(find.text('Zero-Wait Printing Wizard'), findsOneWidget);
    expect(find.text('XEROX & DIGITAL PRINT'), findsOneWidget);

    // Tap Continue to go to page 3
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    expect(find.text('Skip The Queue With QR Pass'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);

    // Tap Get Started
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
  });
}
