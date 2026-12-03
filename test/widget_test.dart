import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/main.dart';
import 'package:kscos_canteen/core/widgets/kscos_brand_logo.dart';

void main() {
  testWidgets('KSCOS brand identity and splash smoke test', (
    WidgetTester tester,
  ) async {
    // Build KSCOS app wrapped in ProviderScope
    await tester.pumpWidget(const ProviderScope(child: KscosApp()));

    // Initial frame verify
    await tester.pump();

    // Verify KSCOS Brand Logo and Wordmark exist
    expect(find.byType(KscosBrandLogo), findsOneWidget);
    expect(find.text('KSCOS'), findsOneWidget);
    expect(find.text('Enjoy Your Food'), findsOneWidget);
  });
}
