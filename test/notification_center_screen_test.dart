import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:kscos_canteen/core/services/notification_engine.dart';
import 'package:kscos_canteen/features/notifications/notification_center_screen.dart';
import 'package:kscos_canteen/shared/repositories/notification_repository.dart';

void main() {
  testWidgets('missing notification service is not presented as empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [notificationRepositoryProvider.overrideWithValue(null)],
        child: const MaterialApp(home: NotificationCenterScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications unavailable'), findsOneWidget);
    expect(find.text('You’re all caught up'), findsNothing);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows an empty state when the recipient has no notifications', (
    tester,
  ) async {
    await _pumpCenter(tester, _FakeNotifications());
    await tester.pumpAndSettle();

    expect(find.text('You’re all caught up'), findsOneWidget);
  });

  testWidgets('shows unread notifications and marks selected item as read', (
    tester,
  ) async {
    final repository = _FakeNotifications(
      items: [_notification('n-1', 'order')],
    );
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Order ready'), findsOneWidget);
    await tester.tap(find.text('Order ready'));
    await tester.pumpAndSettle();

    expect(repository.readIds, ['n-1']);
    expect(find.text('Order destination entity-n-1'), findsOneWidget);
  });

  testWidgets('missing entity reference remains unread', (tester) async {
    final notification = _notification(
      'n-missing-ref',
      'order',
      includeEntityId: false,
    );
    final repository = _FakeNotifications(items: [notification]);
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Order ready'));
    await tester.pumpAndSettle();

    expect(repository.readIds, isEmpty);
    expect(
      find.text(
        'This notification has no available destination and remains unread.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'read update failure keeps notification unread after navigation',
    (tester) async {
      final notification = _notification('n-read-fails', 'order');
      final repository = _FakeNotifications(
        items: [notification],
        markReadError: StateError('offline'),
      );
      await _pumpCenter(tester, repository);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Order ready'));
      await tester.pumpAndSettle();

      expect(
        find.text('Order destination entity-n-read-fails'),
        findsOneWidget,
      );
      expect(
        find.text('Could not open or update this notification. Please retry.'),
        findsOneWidget,
      );
      expect(notification.isRead, isFalse);
    },
  );

  testWidgets('marks an item read without navigating away', (tester) async {
    final repository = _FakeNotifications(
      items: [_notification('n-direct', 'order')],
    );
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mark as read'));
    await tester.pumpAndSettle();

    expect(repository.readIds, ['n-direct']);
    expect(find.text('Order destination entity-n-direct'), findsNothing);
    expect(find.byTooltip('Mark as read'), findsNothing);
  });

  testWidgets('single-item read failure reports retry and does not navigate', (
    tester,
  ) async {
    final repository = _FakeNotifications(
      items: [_notification('n-direct-fails', 'order')],
      markReadError: StateError('offline'),
    );
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mark as read'));
    await tester.pumpAndSettle();

    expect(repository.readIds, isEmpty);
    expect(
      find.text('Could not mark this notification as read. Please retry.'),
      findsOneWidget,
    );
    expect(find.text('Order destination entity-n-direct-fails'), findsNothing);
  });

  testWidgets('mark all as read calls the recipient repository operation', (
    tester,
  ) async {
    final repository = _FakeNotifications(
      items: [_notification('n-1', 'order'), _notification('n-2', 'xerox')],
    );
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();

    expect(repository.markAllReadCalls, 1);
    expect(find.byTooltip('Mark as read'), findsNothing);
  });

  testWidgets('routes Xerox notifications to Xerox history', (tester) async {
    final repository = _FakeNotifications(
      items: [_notification('x-1', 'xerox')],
    );
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xerox ready'));
    await tester.pumpAndSettle();

    expect(repository.readIds, ['x-1']);
    expect(find.text('Xerox destination entity-x-1'), findsOneWidget);
  });

  testWidgets('shows recoverable error state when repository fails', (
    tester,
  ) async {
    final repository = _FakeNotifications(error: StateError('offline'));
    await _pumpCenter(tester, repository);
    await tester.pumpAndSettle();

    expect(find.text('Notifications unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  test(
    'unread count ignores read records and provider deduplicates IDs',
    () async {
      final repository = _FakeNotifications(
        items: [
          _notification('same', 'order'),
          _notification('same', 'order'),
          _notification('read', 'order', isRead: true),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(userNotificationsProvider.future),
        hasLength(2),
      );
      expect(container.read(unreadNotificationCountProvider).value, 1);
    },
  );
}

Future<void> _pumpCenter(
  WidgetTester tester,
  _FakeNotifications repository,
) async {
  final router = GoRouter(
    initialLocation: '/notifications',
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationCenterScreen(),
      ),
      GoRoute(
        path: '/orders/detail/:orderId',
        builder: (context, state) => Scaffold(
          body: Text('Order destination ${state.pathParameters['orderId']}'),
        ),
      ),
      GoRoute(
        path: '/xerox-jobs/:jobId',
        builder: (context, state) => Scaffold(
          body: Text('Xerox destination ${state.pathParameters['jobId']}'),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [notificationRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
}

CampusNotification _notification(
  String id,
  String type, {
  bool isRead = false,
  bool includeEntityId = true,
}) => CampusNotification(
  id: id,
  title: type == 'xerox' ? 'Xerox ready' : 'Order ready',
  message: 'Your request is ready.',
  timestamp: DateTime.utc(2026, 1, 1),
  category: type,
  entityType: type,
  entityId: includeEntityId ? 'entity-$id' : null,
  isRead: isRead,
);

class _FakeNotifications implements NotificationRepository {
  _FakeNotifications({this.items = const [], this.error, this.markReadError});

  final List<CampusNotification> items;
  final Object? error;
  final Object? markReadError;
  final List<String> readIds = [];
  int markAllReadCalls = 0;

  @override
  Future<void> markAllAsRead() async {
    markAllReadCalls++;
    for (var index = 0; index < items.length; index++) {
      items[index] = items[index].copyWith(isRead: true);
    }
  }

  @override
  Future<List<CampusNotification>> fetchNotifications() async {
    if (error != null) throw error!;
    return items;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    if (markReadError != null) throw markReadError!;
    readIds.add(notificationId);
    final index = items.indexWhere((item) => item.id == notificationId);
    if (index != -1) items[index] = items[index].copyWith(isRead: true);
  }
}
