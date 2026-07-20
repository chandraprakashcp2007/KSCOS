import 'package:flutter/material.dart';

enum OrderStatus {
  received,
  paymentVerified,
  kitchenAccepted,
  chefAssigned,
  cooking,
  qualityCheck,
  packing,
  campusDispatch,
  nearBuilding,
  nearClassroom,
  delivered,
  cancelled
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.received: return 'Order Received';
      case OrderStatus.paymentVerified: return 'Payment Verified';
      case OrderStatus.kitchenAccepted: return 'Kitchen Accepted';
      case OrderStatus.chefAssigned: return 'Chef Assigned';
      case OrderStatus.cooking: return 'Cooking in Progress';
      case OrderStatus.qualityCheck: return 'Quality Check';
      case OrderStatus.packing: return 'Packing Food';
      case OrderStatus.campusDispatch: return 'Out for Delivery';
      case OrderStatus.nearBuilding: return 'Reached your Block';
      case OrderStatus.nearClassroom: return 'At your Door';
      case OrderStatus.delivered: return 'Order Delivered';
      case OrderStatus.cancelled: return 'Order Cancelled';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.received: return 'We have received your order.';
      case OrderStatus.paymentVerified: return 'Payment confirmed by campus gateway.';
      case OrderStatus.kitchenAccepted: return 'Chef Rahul is checking your items.';
      case OrderStatus.chefAssigned: return 'Head Chef assigned to your order.';
      case OrderStatus.cooking: return 'Your food is being sizzled with love.';
      case OrderStatus.qualityCheck: return 'Ensuring hot and hygienic standards.';
      case OrderStatus.packing: return 'Sealing the freshness for you.';
      case OrderStatus.campusDispatch: return 'Our delivery star is on the way.';
      case OrderStatus.nearBuilding: return 'Almost there! Reached Block C.';
      case OrderStatus.nearClassroom: return 'Walking towards your room.';
      case OrderStatus.delivered: return 'Enjoy your hot meal! Bon appétit!';
      case OrderStatus.cancelled: return 'This order was cancelled.';
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.received: return Icons.receipt_long_rounded;
      case OrderStatus.paymentVerified: return Icons.account_balance_wallet_rounded;
      case OrderStatus.kitchenAccepted: return Icons.storefront_rounded;
      case OrderStatus.chefAssigned: return Icons.person_pin_rounded;
      case OrderStatus.cooking: return Icons.outdoor_grill_rounded;
      case OrderStatus.qualityCheck: return Icons.fact_check_rounded;
      case OrderStatus.packing: return Icons.inventory_2_rounded;
      case OrderStatus.campusDispatch: return Icons.delivery_dining_rounded;
      case OrderStatus.nearBuilding: return Icons.location_city_rounded;
      case OrderStatus.nearClassroom: return Icons.directions_walk_rounded;
      case OrderStatus.delivered: return Icons.task_alt_rounded;
      case OrderStatus.cancelled: return Icons.cancel_rounded;
    }
  }

  Color get color {
    if (index == OrderStatus.delivered.index) return Colors.green;
    if (index == OrderStatus.cancelled.index) return Colors.red;
    return Colors.blue;
  }
}
