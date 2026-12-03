import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/features/orders/student_counter_center_sheet.dart';
import 'package:kscos_canteen/shared/models/counter_transaction.dart';
import 'package:kscos_canteen/shared/models/student_counter_claim_token.dart';
import 'package:kscos_canteen/shared/repositories/supabase_campus_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class _StudentCenterRepository extends SupabaseCampusRepository {
  final List<CounterTransaction> transactions;
  _StudentCenterRepository(this.transactions);

  final requestedOffsets = <int>[];

  @override
  Future<CounterTransactionPage> fetchCounterTransactionPageForStudent({
    required int offset,
    required int pageSize,
  }) async {
    requestedOffsets.add(offset);
    final page = transactions
        .skip(offset)
        .take(pageSize)
        .toList(growable: false);
    return CounterTransactionPage(
      transactions: page,
      hasNextPage: offset + pageSize < transactions.length,
    );
  }

  @override
  Future<StudentCounterClaimToken> createStudentCounterClaimToken() async =>
      StudentCounterClaimToken(
        token: 'KSCOS-STUDENT-${'a' * 64}',
        expiresAt: DateTime.now().add(const Duration(minutes: 2)),
      );
}

CounterTransaction _transaction({
  String id = 'receipt-1',
  double amount = 25,
}) => CounterTransaction(
  id: id,
  shopId: 'shop-1',
  amount: amount,
  paymentMethod: 'cash',
  paymentStatus: 'paid',
  createdAt: DateTime.now(),
  qrExpiresAt: DateTime.now().add(const Duration(hours: 2)),
  qrRedeemedAt: null,
  items: const [
    CounterTransactionLine(
      itemName: 'Lemon Juice',
      unitPrice: 12.5,
      quantity: 2,
    ),
  ],
);

void main() {
  testWidgets(
    'student center shows linked receipt and issues an expiring identity QR',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseCampusRepositoryProvider.overrideWithValue(
              _StudentCenterRepository([_transaction()]),
            ),
          ],
          child: const MaterialApp(home: StudentCounterCenterSheet()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MY COUNTER PURCHASES'), findsOneWidget);
      expect(find.textContaining('₹25.00'), findsOneWidget);
      expect(find.textContaining('Lemon Juice'), findsNothing);

      await tester.tap(find.text('Create 2-minute identity QR'));
      await tester.pumpAndSettle();

      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.textContaining('Expires'), findsOneWidget);
    },
  );

  testWidgets(
    'student history paginates exactly and filters with recoverable empty state',
    (tester) async {
      final repository = _StudentCenterRepository(
        List.generate(
          31,
          (index) => _transaction(
            id: 'receipt-${index + 1}',
            amount: index == 30 ? 99 : 25,
          ),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseCampusRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(home: StudentCounterCenterSheet()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('₹99.00'), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -1800));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(repository.requestedOffsets, [0, 30]);
      expect(find.text('Page 2'), findsOneWidget);
      expect(find.textContaining('₹99.00'), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(repository.requestedOffsets.last, 0);
      expect(find.textContaining('₹25.00'), findsWidgets);

      await tester.enterText(
        find.byKey(const Key('student-counter-search')),
        'not-a-real-receipt',
      );
      await tester.pump();
      expect(
        find.text('No receipts on this page match the current filters.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(
        find.text('No receipts on this page match the current filters.'),
        findsNothing,
      );
      expect(find.text('Page 1'), findsOneWidget);
    },
  );

  testWidgets(
    'student center shows a real empty state without sample receipts',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseCampusRepositoryProvider.overrideWithValue(
              _StudentCenterRepository(const []),
            ),
          ],
          child: const MaterialApp(home: StudentCounterCenterSheet()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No linked counter purchases yet.'), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);
    },
  );
}
