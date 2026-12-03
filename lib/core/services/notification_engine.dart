import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notification Item model
class CampusNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final String category; // 'order', 'suggestion', 'delivery', 'system'
  final bool isRead;
  final String? entityType;
  final String? entityId;

  const CampusNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.category,
    this.isRead = false,
    this.entityType,
    this.entityId,
  });

  CampusNotification copyWith({bool? isRead}) {
    return CampusNotification(
      id: id,
      title: title,
      message: message,
      timestamp: timestamp,
      category: category,
      isRead: isRead ?? this.isRead,
      entityType: entityType,
      entityId: entityId,
    );
  }
}

/// Smart Context-Aware & Time-Based Campus Notification Engine
class NotificationEngine extends Notifier<List<CampusNotification>> {
  @override
  List<CampusNotification> build() {
    return [
      _getTimeBasedSuggestionNotification(),
      CampusNotification(
        id: 'notif_welcome_1',
        title: 'Welcome to KSCOS Smart Campus Super App',
        message: 'Order food, Xerox printing, fresh juices & stationery with instant QR pass pickup.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        category: 'system',
        isRead: false,
      ),
    ];
  }

  /// Generates dynamic contextual food suggestions based on time of day
  CampusNotification _getTimeBasedSuggestionNotification() {
    final hour = DateTime.now().hour;
    final now = DateTime.now();

    if (hour < 11) {
      return CampusNotification(
        id: 'notif_suggest_${now.millisecondsSinceEpoch}',
        title: 'Morning Breakfast Special',
        message: 'Start your campus day with Hot Crispy Medu Vadas & Ghee Podi Roast Dosa at Main Food Court!',
        timestamp: now,
        category: 'suggestion',
      );
    } else if (hour >= 11 && hour < 16) {
      return CampusNotification(
        id: 'notif_suggest_${now.millisecondsSinceEpoch}',
        title: 'It\'s a Warm Afternoon!',
        message: 'Cool down with Fresh Pomegranate Juice or Belgian Chocolate Shake at Fresh Juice Bar!',
        timestamp: now,
        category: 'suggestion',
      );
    } else if (hour >= 16 && hour < 19) {
      return CampusNotification(
        id: 'notif_suggest_${now.millisecondsSinceEpoch}',
        title: 'Evening Break Snacks',
        message: 'Crispy Veg Spring Rolls and Paneer Tikka Sandwiches are hot and ready at B Block Food Court!',
        timestamp: now,
        category: 'suggestion',
      );
    } else {
      return CampusNotification(
        id: 'notif_suggest_${now.millisecondsSinceEpoch}',
        title: 'Dinner Specials Ready',
        message: 'Special Chilli Parotta and Paneer Butter Masala Combos are cooking at Main Food Court!',
        timestamp: now,
        category: 'suggestion',
      );
    }
  }

  void addNotification({
    required String title,
    required String message,
    required String category,
  }) {
    final notif = CampusNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      timestamp: DateTime.now(),
      category: category,
    );
    state = [notif, ...state];
  }

  void markAsRead(String id) {
    state = state.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();
  }

  void clearAll() {
    state = [];
  }
}

/// Global Provider for Notification Engine
final notificationEngineProvider =
    NotifierProvider<NotificationEngine, List<CampusNotification>>(
      NotificationEngine.new,
    );
