import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/core/services/notification_engine.dart';

void main() {
  group('CampusNotification', () {
    test('creates and copies notification correctly', () {
      final notif = CampusNotification(
        id: 'notif-1',
        title: 'New Order Request',
        message: 'Order #101 received',
        timestamp: DateTime.utc(2026, 12, 3, 12, 0),
        category: 'order',
        isRead: false,
      );

      expect(notif.id, 'notif-1');
      expect(notif.isRead, isFalse);

      final readNotif = notif.copyWith(isRead: true);
      expect(readNotif.isRead, isTrue);
      expect(readNotif.id, 'notif-1');

      final linked = CampusNotification(
        id: 'order-1',
        title: 'Ready',
        message: 'Collect your order',
        timestamp: DateTime.utc(2026),
        category: 'order',
        entityType: 'order',
        entityId: '42',
      ).copyWith(isRead: true);
      expect(linked.entityType, 'order');
      expect(linked.entityId, '42');
    });

    test(
      'notification engine initializes with default time-based suggestion',
      () {
        final engine = NotificationEngine();
        final list = engine.build();

        expect(list.isNotEmpty, isTrue);
        expect(list.any((n) => n.id.contains('notif_welcome')), isTrue);
      },
    );

    test('notification engine adds, marks read, and clears notifications', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final engine = container.read(notificationEngineProvider.notifier);
      expect(container.read(notificationEngineProvider), isNotEmpty);

      engine.addNotification(
        title: 'Order Delivered',
        message: 'Your order #105 was delivered',
        category: 'delivery',
      );

      var notifications = container.read(notificationEngineProvider);
      expect(notifications.first.title, 'Order Delivered');
      expect(notifications.first.isRead, isFalse);

      final addedId = notifications.first.id;
      engine.markAsRead(addedId);
      notifications = container.read(notificationEngineProvider);
      expect(notifications.first.isRead, isTrue);

      engine.clearAll();
      expect(container.read(notificationEngineProvider), isEmpty);
    });
  });
}
