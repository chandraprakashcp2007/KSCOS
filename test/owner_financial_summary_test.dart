import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/owner_financial_summary.dart';

void main() {
  test(
    'custom financial report range uses inclusive dates and exclusive end',
    () {
      final range = OwnerFinancialDateRange.fromInclusiveDates(
        start: DateTime(2026, 2, 28, 15),
        end: DateTime(2026, 3, 1, 8),
      );
      expect(range.fromInclusive, DateTime(2026, 2, 28));
      expect(range.toExclusive, DateTime(2026, 3, 2));
    },
  );

  test(
    'custom report range accepts 93 days and rejects longer or reversed ranges',
    () {
      final maximum = OwnerFinancialDateRange.fromInclusiveDates(
        start: DateTime(2026, 1, 1),
        end: DateTime(2026, 4, 3),
      );
      expect(maximum.toExclusive, DateTime(2026, 4, 4));
      expect(
        () => OwnerFinancialDateRange.fromInclusiveDates(
          start: DateTime(2026, 1, 1),
          end: DateTime(2026, 4, 4),
        ),
        throwsFormatException,
      );
      expect(
        () => OwnerFinancialDateRange.fromInclusiveDates(
          start: DateTime(2026, 2, 1),
          end: DateTime(2026, 1, 31),
        ),
        throwsFormatException,
      );
    },
  );
  test('parses reconciled owner financial totals', () {
    final report = OwnerFinancialSummary.fromJson({
      'shop_id': 'shop-a',
      'from': '2026-12-01T00:00:00Z',
      'to': '2026-12-02T00:00:00Z',
      'order_count': 3,
      'counter_sale_count': 1,
      'cancelled_count': 1,
      'gross_sales': 500,
      'cash_sales': 300,
      'online_sales': 200,
      'refunds': 50,
      'net_sales': 450,
      'average_order_value': 125,
      'pending_refunds': 1,
      'active_orders': 2,
    });
    expect(report.netSales, 450);
    expect(report.cashSales + report.onlineSales, report.grossSales);
  });

  test('rejects inconsistent or malformed financial totals', () {
    final invalid = <String, dynamic>{
      'shop_id': 'shop-a',
      'from': '2026-12-01T00:00:00Z',
      'to': '2026-12-02T00:00:00Z',
      'order_count': 1,
      'counter_sale_count': 0,
      'cancelled_count': 0,
      'gross_sales': 100,
      'cash_sales': 80,
      'online_sales': 10,
      'refunds': 0,
      'net_sales': 100,
      'average_order_value': 100,
      'pending_refunds': 0,
      'active_orders': 1,
    };
    expect(
      () => OwnerFinancialSummary.fromJson(invalid),
      throwsFormatException,
    );
    invalid['cash_sales'] = -1;
    expect(
      () => OwnerFinancialSummary.fromJson(invalid),
      throwsFormatException,
    );
  });
}
