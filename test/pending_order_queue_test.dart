import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/cart_item.dart';
import 'package:kscos_canteen/shared/models/menu_item.dart';
import 'package:kscos_canteen/shared/models/order.dart';
import 'package:kscos_canteen/shared/models/order_submission.dart';
import 'package:kscos_canteen/shared/repositories/pending_order_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const item = MenuItem(
    id: 'tea-1',
    shopId: 'shop-food',
    name: 'Tea',
    description: 'Hot tea',
    price: 12,
    category: 'Drinks',
    imageUrl: '',
    isAvailable: true,
    customOptions: {
      'sizes': ['small', 'large'],
    },
  );
  final request = OrderSubmissionRequest.create(
    studentId: 'student-1',
    shopId: 'shop-food',
    items: const [CartItem(item: item, quantity: 2, selectedOption: 'large')],
    couponCode: 'KIOT20',
    idempotencyKey: 'stable-request-key',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('operation survives a new queue/store instance with request identity intact', () async {
    final queue = PendingOrderQueue(SharedPreferencesPendingOrderQueueStore());
    await queue.enqueue(
      request: request,
      studentName: 'Student',
      shopName: 'Food Court',
      now: DateTime.utc(2026, 11, 30, 10),
      initialError: 'Connection timeout',
    );

    final restored = await PendingOrderQueue(
      SharedPreferencesPendingOrderQueueStore(),
    ).find(request.idempotencyKey);

    expect(restored, isNotNull);
    expect(restored!.status, PendingOperationStatus.queued);
    expect(
      restored.buildRequest().toRpcParameters(),
      request.toRpcParameters(),
    );
    expect(restored.attempts, 1);
    expect(restored.serverOrderId, isNull);
  });

  test(
    'reusing an idempotency key cannot enqueue a different request',
    () async {
      final queue = PendingOrderQueue(
        SharedPreferencesPendingOrderQueueStore(),
      );
      await queue.enqueue(
        request: request,
        studentName: 'Student',
        shopName: 'Food Court',
        initialError: 'Timeout',
      );

      final changed = OrderSubmissionRequest.create(
        studentId: request.studentId,
        shopId: request.shopId,
        items: const [CartItem(item: item, quantity: 3)],
        couponCode: request.couponCode,
        idempotencyKey: request.idempotencyKey,
      );
      await expectLater(
        () => queue.enqueue(
          request: changed,
          studentName: 'Student',
          shopName: 'Food Court',
          initialError: 'Timeout',
        ),
        throwsStateError,
      );
    },
  );

  test('transient failure backs off and retries the same request before confirmation', () async {
    final queue = PendingOrderQueue(SharedPreferencesPendingOrderQueueStore());
    final start = DateTime.utc(2026, 11, 30, 10);
    await queue.enqueue(
      request: request,
      studentName: 'Student',
      shopName: 'Food Court',
      now: start,
      initialError: 'The first response timed out.',
    );

    var calls = 0;
    final tooSoon = await queue.retryOne(
      idempotencyKey: request.idempotencyKey,
      now: start.add(const Duration(seconds: 1)),
      submit: (_) async {
        calls++;
        return _serverOrder();
      },
    );
    expect(tooSoon!.status, PendingOperationStatus.queued);
    expect(calls, 0);

    final afterFailure = await queue.retryOne(
      idempotencyKey: request.idempotencyKey,
      now: start.add(const Duration(seconds: 2)),
      submit: (operation) async {
        calls++;
        expect(operation.buildRequest().idempotencyKey, request.idempotencyKey);
        throw StateError('Network is still unavailable.');
      },
    );
    expect(afterFailure!.status, PendingOperationStatus.queued);
    expect(afterFailure.serverOrderId, isNull);
    expect(afterFailure.attempts, 2);
    expect(afterFailure.nextAttemptAt, start.add(const Duration(seconds: 6)));

    final confirmed = await queue.retryOne(
      idempotencyKey: request.idempotencyKey,
      now: start.add(const Duration(seconds: 6)),
      submit: (operation) async {
        calls++;
        expect(
          operation.buildRequest().toRpcParameters(),
          request.toRpcParameters(),
        );
        return _serverOrder();
      },
    );
    expect(confirmed!.status, PendingOperationStatus.completed);
    expect(confirmed.serverOrderId, 'server-order-9');
    expect(confirmed.confirmedTotal, 24);
    expect(calls, 2);
  });

  test(
    'permanent server rejection is preserved without automatic or manual retry',
    () async {
      final queue = PendingOrderQueue(
        SharedPreferencesPendingOrderQueueStore(),
      );
      final rejected = await queue.enqueue(
        request: request,
        studentName: 'Student',
        shopName: 'Food Court',
        initialError: 'Product is unavailable or its price changed.',
        retryable: false,
      );
      expect(rejected.status, PendingOperationStatus.failed);
      expect(rejected.retryable, isFalse);

      var submissions = 0;
      final retried = await queue.retryOne(
        idempotencyKey: request.idempotencyKey,
        force: true,
        submit: (_) async {
          submissions++;
          return _serverOrder();
        },
      );
      expect(retried!.status, PendingOperationStatus.failed);
      expect(submissions, 0);
      expect(await queue.retryFailed(request.idempotencyKey), isNull);

      final restored = await PendingOrderQueue(
        SharedPreferencesPendingOrderQueueStore(),
      ).find(request.idempotencyKey);
      expect(restored!.retryable, isFalse);
      expect(restored.lastError, contains('price changed'));
    },
  );

  test('a permanent rejection during synchronization becomes a terminal failed record', () async {
    final queue = PendingOrderQueue(SharedPreferencesPendingOrderQueueStore());
    final start = DateTime.utc(2026, 11, 30, 10);
    await queue.enqueue(
      request: request,
      studentName: 'Student',
      shopName: 'Food Court',
      initialError: 'Timeout',
      now: start,
    );

    final result = await queue.retryOne(
      idempotencyKey: request.idempotencyKey,
      now: start.add(const Duration(seconds: 2)),
      submit: (_) async =>
          throw const PendingOrderRejected('Stock is no longer available.'),
    );
    expect(result!.status, PendingOperationStatus.failed);
    expect(result.retryable, isFalse);
    expect(result.nextAttemptAt, isNull);
    expect(result.lastError, contains('Stock is no longer available'));
  });

  test('concurrent retries share one in-flight server submission', () async {
    final queue = PendingOrderQueue(_MemoryQueueStore());
    await queue.enqueue(
      request: request,
      studentName: 'Student',
      shopName: 'Food Court',
      initialError: 'Timeout',
    );
    final response = Completer<Order>();
    var submissions = 0;
    final first = queue.retryOne(
      idempotencyKey: request.idempotencyKey,
      force: true,
      submit: (_) {
        submissions++;
        return response.future;
      },
    );
    await Future<void>.delayed(Duration.zero);
    final second = await queue.retryOne(
      idempotencyKey: request.idempotencyKey,
      force: true,
      submit: (_) async {
        submissions++;
        return _serverOrder();
      },
    );
    expect(second, isNull);
    expect(submissions, 1);
    response.complete(_serverOrder());
    expect((await first)!.status, PendingOperationStatus.completed);
    expect(submissions, 1);
  });

  test('an operation left processing by app shutdown is recovered for idempotent retry', () async {
    final store = SharedPreferencesPendingOrderQueueStore();
    final queue = PendingOrderQueue(store);
    final operation = await queue.enqueue(
      request: request,
      studentName: 'Student',
      shopName: 'Food Court',
      initialError: 'Timeout',
    );
    await store.save([
      operation.copyWith(status: PendingOperationStatus.processing),
    ]);

    final recovered = await queue.find(request.idempotencyKey);

    expect(recovered!.status, PendingOperationStatus.queued);
    expect(recovered.lastError, contains('app closed'));
    expect(recovered.idempotencyKey, operation.idempotencyKey);
  });

  test(
    'sync only submits the currently authenticated student operations',
    () async {
      final store = _MemoryQueueStore();
      final queue = PendingOrderQueue(store);
      await queue.enqueue(
        request: request,
        studentName: 'Student',
        shopName: 'Food Court',
        initialError: 'Timeout',
        now: DateTime.utc(2026, 11, 30),
      );
      final otherRequest = OrderSubmissionRequest.create(
        studentId: 'student-2',
        shopId: 'shop-food',
        items: const [CartItem(item: item, quantity: 1)],
        couponCode: null,
        idempotencyKey: 'other-student-key',
      );
      await queue.enqueue(
        request: otherRequest,
        studentName: 'Other',
        shopName: 'Food Court',
        initialError: 'Timeout',
        now: DateTime.utc(2026, 11, 30),
      );
      var submissions = 0;

      await queue.syncDue(
        studentId: 'student-1',
        now: DateTime.utc(2026, 11, 30, 0, 0, 5),
        submit: (_) async {
          submissions++;
          return _serverOrder();
        },
      );

      expect(submissions, 1);
      expect(
        (await queue.find('other-student-key'))!.status,
        PendingOperationStatus.queued,
      );
    },
  );
}

Order _serverOrder() => Order(
  id: 'server-order-9',
  shopId: 'shop-food',
  shopName: 'Food Court',
  studentId: 'student-1',
  studentName: 'Student',
  items: const [],
  totalAmount: 24,
  status: OrderStatus.pendingAcceptance,
  createdAt: DateTime.utc(2026, 11, 30),
  pickupToken: 'server-issued-secret',
);

class _MemoryQueueStore implements PendingOrderQueueStore {
  List<PendingOrderOperation> operations = [];

  @override
  Future<List<PendingOrderOperation>> load() async =>
      List<PendingOrderOperation>.from(operations);

  @override
  Future<void> save(List<PendingOrderOperation> value) async {
    operations = List<PendingOrderOperation>.from(value);
  }
}
