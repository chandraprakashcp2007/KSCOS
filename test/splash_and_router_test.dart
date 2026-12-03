import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kscos_canteen/core/services/app_preferences_service.dart';
import 'package:kscos_canteen/features/splash/splash_screen.dart';

void main() {
  group('Milestone 2: Splash & Onboarding Persistence Tests', () {
    testWidgets(
      'Splash screen reveals brand elements and triggers callback on completion',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'has_completed_onboarding': false,
        });
        final prefs = await SharedPreferences.getInstance();

        bool callbackFired = false;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              home: SplashScreen(
                onAnimationComplete: () => callbackFired = true,
              ),
            ),
          ),
        );

        // Verify splash brand elements
        expect(find.text('KIOT CAMPUS SUPER APP'), findsOneWidget);
        expect(find.text('Enjoy Your Food'), findsOneWidget);

        // Advance animation timer and pending timer
        await tester.pump(const Duration(seconds: 4));
        await tester.pump(const Duration(seconds: 1));

        expect(callbackFired, isTrue);
      },
    );

    test(
      'AppPreferencesService reads and persists onboarding status correctly',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final prefsService = AppPreferencesService(prefs);

        expect(prefsService.hasCompletedOnboarding, isFalse);
        await prefsService.setOnboardingCompleted(true);
        expect(prefsService.hasCompletedOnboarding, isTrue);
      },
    );
  });
}
