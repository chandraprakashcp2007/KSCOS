import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/repositories/admin_repository.dart';

void main() {
  group('AdminOperationalSummary', () {
    test('empty creates zeroed summary', () {
      final summary = AdminOperationalSummary.empty();
      expect(summary.capturedGross, 0.0);
      expect(summary.recordedRefunds, 0.0);
      expect(summary.netAfterRecordedRefunds, 0.0);
      expect(summary.activeStallsCount, 0);
      expect(summary.totalDeliveriesCount, 0);
    });

    test('net after recorded refunds subtracts order and counter refunds', () {
      final summary = AdminOperationalSummary.fromRows(
        orders: [
          {
            'payment_status': 'paid',
            'total_amount': 120.50,
            'refund_status': 'not_applicable',
            'refund_amount': 0,
          },
          {
            'payment_status': 'pending',
            'total_amount': 900,
            'refund_status': 'pending',
            'refund_amount': 0,
          },
          {
            'payment_status': 'failed',
            'total_amount': 700,
            'refund_status': 'not_applicable',
            'refund_amount': 0,
          },
          {
            'payment_status': 'refunded',
            'total_amount': 50,
            'refund_status': 'processed',
            'refund_amount': 50,
          },
          {
            'payment_status': 'paid',
            'total_amount': 30,
            'refund_status': 'processed',
            'refund_amount': 5,
          },
        ],
        counterTransactions: [
          {'payment_status': 'paid', 'amount': 25},
          {'payment_status': 'refunded', 'amount': 10},
        ],
        shops: [
          {'is_open': true},
          {'is_open': false},
        ],
        deliveries: [
          {'status': 'delivered'},
          {'status': 'accepted'},
        ],
      );

      expect(summary.capturedGross, 235.50);
      expect(summary.recordedRefunds, 65.0);
      expect(summary.netAfterRecordedRefunds, 170.50);
      expect(summary.activeStallsCount, 1);
      expect(summary.totalDeliveriesCount, 1);
    });

    test(
      'operational exceptions count server statuses and inventory thresholds',
      () {
        final summary = AdminOperationalSummary.fromRows(
          orders: [
            {'payment_status': 'pending', 'refund_status': 'pending'},
            {'payment_status': 'failed', 'refund_status': 'not_applicable'},
            {
              'payment_status': 'paid',
              'total_amount': 5,
              'refund_status': 'not_applicable',
            },
          ],
          counterTransactions: [
            {'payment_status': 'pending'},
            {'payment_status': 'failed'},
          ],
          shops: const [],
          deliveries: [
            {'status': 'offered'},
            {'status': 'accepted'},
            {'status': 'pickedUp'},
            {'status': 'delivered'},
            {'status': 'cancelled'},
          ],
          xeroxJobs: [
            {'status': 'pending'},
            {'status': 'accepted'},
            {'status': 'processing'},
            {'status': 'ready'},
            {'status': 'collected'},
          ],
          inventory: [
            {'quantity': 2, 'low_stock_threshold': 5},
            {'quantity': 0, 'low_stock_threshold': 5},
            {'quantity': 7, 'low_stock_threshold': 5},
          ],
        );

        expect(summary.pendingPaymentsCount, 2);
        expect(summary.failedPaymentsCount, 2);
        expect(summary.pendingRefundRequestsCount, 1);
        expect(summary.openXeroxJobsCount, 3);
        expect(summary.activeDeliveryAssignmentsCount, 3);
        expect(summary.totalDeliveriesCount, 1);
        expect(summary.trackedInventoryProductsCount, 3);
        expect(summary.lowStockProductsCount, 1);
        expect(summary.outOfStockProductsCount, 1);
      },
    );

    test('rejects malformed inventory exception rows', () {
      expect(
        () => AdminOperationalSummary.fromRows(
          orders: const [],
          counterTransactions: const [],
          shops: const [],
          deliveries: const [],
          inventory: [
            {'quantity': -1, 'low_stock_threshold': 5},
          ],
        ),
        throwsFormatException,
      );
    });

    test('rejects recorded refunds above captured payments', () {
      expect(
        () => AdminOperationalSummary.fromRows(
          orders: [
            {
              'payment_status': 'paid',
              'total_amount': 10,
              'refund_status': 'processed',
              'refund_amount': 11,
            },
          ],
          counterTransactions: const [],
          shops: const [],
          deliveries: const [],
        ),
        throwsFormatException,
      );
    });

    test('holds assigned metrics correctly', () {
      const summary = AdminOperationalSummary(
        capturedGross: 12500.50,
        recordedRefunds: 0,
        activeStallsCount: 4,
        totalDeliveriesCount: 38,
      );
      expect(summary.capturedGross, 12500.50);
      expect(summary.netAfterRecordedRefunds, 12500.50);
      expect(summary.activeStallsCount, 4);
      expect(summary.totalDeliveriesCount, 38);
    });
  });

  group('AdminAuditEvent', () {
    test('parses order status event row into AdminAuditEvent', () {
      final event = AdminAuditEvent.fromOrderEvent({
        'id': 'evt-100',
        'order_id': 'ord-55',
        'from_status': 'pending_acceptance',
        'to_status': 'accepted',
        'created_at': '2026-11-30T10:00:00Z',
        'actor_id': 'staff-1',
      });

      expect(event.id, 'evt-100');
      expect(event.eventType, 'order_status_change');
      expect(event.description, contains('ord-55'));
      expect(event.description, contains('pending_acceptance to accepted'));
      expect(event.actorId, 'staff-1');
    });
  });
}
