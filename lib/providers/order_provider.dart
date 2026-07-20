import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/order_status.dart';
import '../repositories/order_repository.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderRepository _repository = OrderRepository();
  OrderModel? _currentOrder;
  bool _isLoading = false;

  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;

  void setCurrentOrder(OrderModel order) {
    _currentOrder = order;
    notifyListeners();
  }

  Future<void> fetchOrder(String orderId) async {
    _isLoading = true;
    notifyListeners();
    _currentOrder = await _repository.getOrderDetails(orderId);
    _isLoading = false;
    notifyListeners();
  }

  void updateStatus(OrderStatus newStatus) {
    if (_currentOrder != null) {
      _currentOrder = _currentOrder!.copyWith(
        orderStatus: newStatus.toString().split('.').last,
      );
      _handleStatusEffects(newStatus);
      notifyListeners();
    }
  }

  void _handleStatusEffects(OrderStatus status) {
    switch (status) {
      case OrderStatus.kitchenAccepted:
        AudioService.playOrderAccepted();
        NotificationService.showNotification(
          id: 1,
          title: 'Order Accepted',
          body: 'The kitchen has started preparing your food.',
        );
        break;
      case OrderStatus.cooking:
        AudioService.playCookingStarted();
        break;
      case OrderStatus.delivered:
        AudioService.playDelivered();
        NotificationService.showNotification(
          id: 1,
          title: 'Delivered',
          body: 'Enjoy your meal!',
        );
        break;
      default:
        break;
    }
  }
}
