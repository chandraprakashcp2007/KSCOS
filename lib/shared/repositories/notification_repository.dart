import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/notification_engine.dart';
import '../../core/services/supabase_auth_service.dart';
import 'server_page_loader.dart';

abstract interface class NotificationRepository {
  Future<List<CampusNotification>> fetchNotifications();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
}

class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<CampusNotification>> fetchNotifications() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to view notifications.');
    }

    return fetchAllServerPages<CampusNotification>(
      idOf: (notification) => notification.id,
      loadPage: (offset, pageSize) async {
        final rows = await _client
            .from('notifications')
            .select(
              'id, title, message, created_at, read_at, notification_type, entity_type, entity_id',
            )
            .eq('recipient_id', user.id)
            .order('created_at', ascending: false)
            .order('id', ascending: false)
            .range(offset, offset + pageSize - 1);

        return rows
            .map((row) {
              final timestamp = DateTime.tryParse(
                row['created_at'] as String? ?? '',
              );
              if (timestamp == null) {
                throw const FormatException(
                  'Notification timestamp is invalid.',
                );
              }
              return CampusNotification(
                id: row['id'] as String,
                title: row['title'] as String,
                message: row['message'] as String,
                timestamp: timestamp.toLocal(),
                category: row['notification_type'] as String? ?? 'system',
                isRead: row['read_at'] != null,
                entityType: row['entity_type'] as String?,
                entityId: row['entity_id'] as String?,
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<void> markAllAsRead() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to update notifications.');
    }

    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('recipient_id', user.id)
        .isFilter('read_at', null);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to update notifications.');
    }

    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', notificationId)
        .eq('recipient_id', user.id)
        .isFilter('read_at', null);
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository?>((ref) {
  try {
    return SupabaseNotificationRepository(Supabase.instance.client);
  } catch (_) {
    return null;
  }
});

final userNotificationsProvider = FutureProvider<List<CampusNotification>>((
  ref,
) async {
  if (ref.watch(supabaseAuthServiceProvider).currentSession.isDemo) {
    return const [];
  }
  final repo = ref.watch(notificationRepositoryProvider);
  if (repo == null) {
    throw StateError('Notification service is not configured.');
  }
  final notifications = await repo.fetchNotifications();
  final uniqueById = <String, CampusNotification>{};
  for (final notification in notifications) {
    uniqueById.putIfAbsent(notification.id, () => notification);
  }
  return List.unmodifiable(uniqueById.values);
});

final unreadNotificationCountProvider = Provider<AsyncValue<int>>((ref) {
  return ref
      .watch(userNotificationsProvider)
      .whenData((items) => items.where((item) => !item.isRead).length);
});
