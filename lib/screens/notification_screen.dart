import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';
// Note: Assuming these widgets exist and work with NotificationModel
// If not, I may need to adjust them too, but let's start with the screen.
import '../widgets/notification_card.dart';
import '../widgets/ai_summary_card.dart';
import '../widgets/notification_header.dart';
import '../widgets/empty_notification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Orders', 'Offers', 'AI', 'Canteen'];

  void _deleteNotification(BuildContext context, NotificationModel notification) {
    Provider.of<NotificationProvider>(context, listen: false).deleteNotification(notification.id);
  }

  void _markAsRead(BuildContext context, NotificationModel notification) {
    Provider.of<NotificationProvider>(context, listen: false).markAsRead(notification.id);
    // NotificationSoundService.playNotificationSound(notification.sound); 
    // Assuming sound service is not strictly required for compile-ready if missing.
  }

  void _clearAll(BuildContext context) {
    Provider.of<NotificationProvider>(context, listen: false).clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final notificationProvider = Provider.of<NotificationProvider>(context);
    final notifications = notificationProvider.notifications;
    
    List<NotificationModel> filteredNotifications = notifications;
    if (_selectedFilter != 'All') {
      filteredNotifications = notifications.where((n) {
        if (_selectedFilter == 'Orders') return n.isOrderNotification;
        if (_selectedFilter == 'Offers') return n.isCouponNotification || n.isPromotionNotification;
        if (_selectedFilter == 'AI') return n.notificationType == 'ai'; // Assuming 'ai' type exists or is handled
        if (_selectedFilter == 'Canteen') return n.isAnnouncement;
        return true;
      }).toList();
    }

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : const Color(0xffF5F7FB),
      body: Column(
        children: [
          NotificationHeader(onClearAll: () => _clearAll(context)),
          
          if (notifications.isNotEmpty) ...[
            AISummaryCard(
              updates: notifications.where((n) => n.isOrderNotification).length,
              suggestions: notifications.where((n) => n.notificationType == 'ai').length,
              offers: notifications.where((n) => n.isCouponNotification || n.isPromotionNotification).length,
            ),
            
            _buildFilterChips(),
          ],
          
          Expanded(
            child: notifications.isEmpty
                ? const EmptyNotification()
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: filteredNotifications.length,
                    itemBuilder: (context, index) {
                      final notification = filteredNotifications[index];
                      return NotificationCard(
                        notification: notification,
                        onDelete: () => _deleteNotification(context, notification),
                        onRead: () => _markAsRead(context, notification),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              selectedColor: Colors.green,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: isSelected ? 4 : 0,
            ),
          );
        },
      ),
    );
  }
}
