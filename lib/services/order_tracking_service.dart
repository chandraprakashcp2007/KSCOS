import 'dart:async';
import '../models/order_status.dart';
import '../providers/order_provider.dart';

class OrderTrackingService {
  Timer? _timer;

  void startSimulatedTracking(OrderProvider provider) {
    int currentStep = provider.currentOrder?.status.index ?? 0;
    
    _timer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (currentStep < OrderStatus.values.length - 1) {
        currentStep++;
        provider.updateStatus(OrderStatus.values[currentStep]);
      } else {
        timer.cancel();
      }
    });
  }

  void stopTracking() {
    _timer?.cancel();
  }
}
