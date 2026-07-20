import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../models/order_status.dart';

class LiveEventsFeed extends StatelessWidget {
  final OrderStatus currentStatus;
  const LiveEventsFeed({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    // Generate events based on current status
    final events = _generateEvents();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            "Live Updates",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Container(
                width: 220,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blue.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(event.icon, size: 16, color: Colors.blue),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            event.time,
                            style: TextStyle(color: Colors.grey[500], fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.2, end: 0);
            },
          ),
        ),
      ],
    );
  }

  List<_EventItem> _generateEvents() {
    List<_EventItem> items = [];
    final now = DateTime.now();
    
    if (currentStatus.index >= OrderStatus.received.index) {
      items.add(_EventItem(Icons.receipt, "Order Received", DateFormat.jm().format(now.subtract(const Duration(minutes: 15)))));
    }
    if (currentStatus.index >= OrderStatus.paymentVerified.index) {
      items.add(_EventItem(Icons.verified, "Payment Verified", DateFormat.jm().format(now.subtract(const Duration(minutes: 14)))));
    }
    if (currentStatus.index >= OrderStatus.kitchenAccepted.index) {
      items.add(_EventItem(Icons.restaurant, "Chef Rahul started cooking", DateFormat.jm().format(now.subtract(const Duration(minutes: 10)))));
    }
    if (currentStatus.index >= OrderStatus.packing.index) {
      items.add(_EventItem(Icons.inventory, "Order Packed", DateFormat.jm().format(now.subtract(const Duration(minutes: 2)))));
    }
    if (currentStatus.index >= OrderStatus.campusDispatch.index) {
      items.add(_EventItem(Icons.delivery_dining, "Delivery Partner assigned", "Just now"));
    }
    
    return items.reversed.toList();
  }
}

class _EventItem {
  final IconData icon;
  final String title;
  final String time;
  _EventItem(this.icon, this.title, this.time);
}
