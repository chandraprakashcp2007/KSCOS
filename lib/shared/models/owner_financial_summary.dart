class OwnerFinancialDateRange {
  const OwnerFinancialDateRange._({
    required this.fromInclusive,
    required this.toExclusive,
  });

  static const maximumCalendarDays = 93;

  final DateTime fromInclusive;
  final DateTime toExclusive;

  factory OwnerFinancialDateRange.fromInclusiveDates({
    required DateTime start,
    required DateTime end,
  }) {
    final from = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final calendarDays =
        DateTime.utc(
          endDay.year,
          endDay.month,
          endDay.day,
        ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
        1;
    if (calendarDays < 1 || calendarDays > maximumCalendarDays) {
      throw const FormatException(
        'Choose a date range of 1 to 93 calendar days.',
      );
    }
    return OwnerFinancialDateRange._(
      fromInclusive: from,
      toExclusive: endDay.add(const Duration(days: 1)),
    );
  }
}

class OwnerFinancialSummary {
  final String shopId;
  final DateTime from;
  final DateTime to;
  final int orderCount;
  final int counterSaleCount;
  final int cancelledCount;
  final double grossSales;
  final double cashSales;
  final double onlineSales;
  final double refunds;
  final double netSales;
  final double averageOrderValue;
  final int pendingRefunds;
  final int activeOrders;

  const OwnerFinancialSummary({
    required this.shopId,
    required this.from,
    required this.to,
    required this.orderCount,
    required this.counterSaleCount,
    required this.cancelledCount,
    required this.grossSales,
    required this.cashSales,
    required this.onlineSales,
    required this.refunds,
    required this.netSales,
    required this.averageOrderValue,
    required this.pendingRefunds,
    required this.activeOrders,
  });

  factory OwnerFinancialSummary.fromJson(Map<String, dynamic> json) {
    String requiredString(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Missing financial field: $key.');
      }
      return value;
    }

    DateTime date(String key) {
      final value = DateTime.tryParse(requiredString(key));
      if (value == null) throw FormatException('Invalid financial date: $key.');
      return value.toLocal();
    }

    int integer(String key) {
      final value = json[key];
      if (value is! num || value < 0 || value % 1 != 0) {
        throw FormatException('Invalid financial count: $key.');
      }
      return value.toInt();
    }

    double money(String key) {
      final value = json[key];
      if (value is! num || !value.toDouble().isFinite || value < 0) {
        throw FormatException('Invalid financial amount: $key.');
      }
      return value.toDouble();
    }

    final gross = money('gross_sales');
    final cash = money('cash_sales');
    final online = money('online_sales');
    final refunds = money('refunds');
    final net = money('net_sales');
    final average = money('average_order_value');
    if ((cash + online - gross).abs() > 0.02 ||
        (gross - refunds - net).abs() > 0.02) {
      throw const FormatException('Financial totals do not reconcile.');
    }

    return OwnerFinancialSummary(
      shopId: requiredString('shop_id'),
      from: date('from'),
      to: date('to'),
      orderCount: integer('order_count'),
      counterSaleCount: integer('counter_sale_count'),
      cancelledCount: integer('cancelled_count'),
      grossSales: gross,
      cashSales: cash,
      onlineSales: online,
      refunds: refunds,
      netSales: net,
      averageOrderValue: average,
      pendingRefunds: integer('pending_refunds'),
      activeOrders: integer('active_orders'),
    );
  }
}
