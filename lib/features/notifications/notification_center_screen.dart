import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../shared/repositories/notification_repository.dart';
import '../../core/services/notification_engine.dart';

class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemo = ref.watch(supabaseAuthServiceProvider).currentSession.isDemo;
    if (isDemo) {
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(title: const Text('Demo notifications')),
        body: ListView(
          children: const [
            DemoModeBanner(
              message: 'Simulated notifications only · No live notification records are read.',
            ),
            _NoticeState(
              icon: Icons.notifications_none_rounded,
              title: 'No demo events yet',
              message: 'Demo order and service notifications are not generated in this local walkthrough.',
            ),
          ],
        ),
      );
    }
    final notifications = ref.watch(userNotificationsProvider);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.graphiteSurface,
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: () => _markAllAsRead(context, ref),
            icon: const Icon(Icons.done_all_rounded),
          ),
          IconButton(
            tooltip: 'Refresh notifications',
            onPressed: () => ref.invalidate(userNotificationsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: notifications.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _NoticeState(
          icon: Icons.cloud_off_outlined,
          title: 'Notifications unavailable',
          message: 'Your notifications could not be loaded. Check your connection and try again.',
          action: TextButton.icon(
            onPressed: () => ref.invalidate(userNotificationsProvider),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ),
        data: (items) => items.isEmpty
            ? const _NoticeState(
                icon: Icons.notifications_none_rounded,
                title: 'You’re all caught up',
                message: 'Order and service updates will appear here when they are available.',
              )
            : RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(userNotificationsProvider);
                  await ref.read(userNotificationsProvider.future);
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _NotificationTile(notification: items[index]),
                ),
              ),
      ),
    );
  }

  Future<void> _markAllAsRead(BuildContext context, WidgetRef ref) async {
    try {
      final repository = ref.read(notificationRepositoryProvider);
      if (repository == null) {
        throw StateError('Notification service is unavailable.');
      }
      await repository.markAllAsRead();
      ref.invalidate(userNotificationsProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not mark notifications as read. Please retry.',
            ),
          ),
        );
      }
    }
  }
}

class _NotificationTile extends ConsumerStatefulWidget {
  const _NotificationTile({required this.notification});

  final CampusNotification notification;

  @override
  ConsumerState<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends ConsumerState<_NotificationTile> {
  bool _opening = false;
  bool _markingRead = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.notification;
    return Material(
      color: item.isRead ? AppColors.charcoalCard : AppColors.charcoalElevated,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _opening ? null : () => _open(item),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.goldPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  _iconFor(item.category),
                  color: AppColors.goldChampagne,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.goldPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      _relativeTime(item.timestamp),
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.isRead)
                IconButton(
                  tooltip: 'Mark as read',
                  onPressed: _opening || _markingRead
                      ? null
                      : () => _markAsRead(item),
                  icon: _markingRead
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.done_rounded),
                )
              else if (_opening)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 8),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _markAsRead(CampusNotification item) async {
    if (_opening || _markingRead || item.isRead) return;
    setState(() => _markingRead = true);
    try {
      final repository = ref.read(notificationRepositoryProvider);
      if (repository == null) {
        throw StateError('Notification service is unavailable.');
      }
      await repository.markAsRead(item.id);
      if (mounted) ref.invalidate(userNotificationsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not mark this notification as read. Please retry.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _markingRead = false);
    }
  }

  Future<void> _open(CampusNotification item) async {
    if (_opening || _markingRead) return;
    setState(() => _opening = true);
    try {
      final type = (item.entityType ?? item.category).toLowerCase();
      final entityId = item.entityId?.trim();
      final destination = entityId == null || entityId.isEmpty
          ? null
          : type.contains('xerox') || type.contains('print')
          ? AppRoutes.xeroxJobPath(entityId)
          : type.contains('order') || type.contains('delivery')
          ? AppRoutes.orderDetailsPath(entityId)
          : null;

      if (destination == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This notification has no available destination and remains unread.',
            ),
          ),
        );
        return;
      }

      if (!mounted) return;
      context.push(destination);
      if (!item.isRead) {
        final repository = ref.read(notificationRepositoryProvider);
        if (repository == null) {
          throw StateError('Notification service is unavailable.');
        }
        await repository.markAsRead(item.id);
      }
      ref.invalidate(userNotificationsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not open or update this notification. Please retry.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  IconData _iconFor(String category) {
    final value = category.toLowerCase();
    if (value.contains('xerox') || value.contains('print')) {
      return Icons.print_rounded;
    }
    if (value.contains('delivery')) return Icons.delivery_dining_rounded;
    if (value.contains('order')) return Icons.receipt_long_rounded;
    return Icons.campaign_outlined;
  }

  String _relativeTime(DateTime date) {
    final age = DateTime.now().difference(date);
    if (age.inMinutes < 1) return 'Just now';
    if (age.inHours < 1) return '${age.inMinutes} min ago';
    if (age.inDays < 1) return '${age.inHours} hr ago';
    if (age.inDays < 7) return '${age.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _NoticeState extends StatelessWidget {
  const _NoticeState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.goldChampagne),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    ),
  );
}
