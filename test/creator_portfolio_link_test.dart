import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/widgets/creator_portfolio_link.dart';

void main() {
  testWidgets('opens the verified creator portfolio deployment', (
    tester,
  ) async {
    Uri? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreatorPortfolioLink(
            onLaunch: (uri) async {
              opened = uri;
              return true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Developed by Chandra Prakash'));
    await tester.pumpAndSettle();
    expect(opened, CreatorPortfolioLink.portfolioUri);
    expect(opened!.host, 'protfolio-eight-mauve.vercel.app');
  });

  testWidgets('shows recovery feedback when the external link cannot open', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CreatorPortfolioLink(onLaunch: _failedLaunch)),
      ),
    );

    await tester.tap(find.text('Developed by Chandra Prakash'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('portfolio could not be opened'),
      findsOneWidget,
    );
  });
}

Future<bool> _failedLaunch(Uri uri) async => false;
