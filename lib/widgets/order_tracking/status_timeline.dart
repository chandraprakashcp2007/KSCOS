import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timelines_plus/timelines_plus.dart';

import '../../models/order_status.dart';

class StatusTimeline extends StatelessWidget {
  final OrderStatus currentStatus;

  const StatusTimeline({
    super.key,
    required this.currentStatus,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: Timeline.tileBuilder(
        theme: TimelineThemeData(
          direction: Axis.horizontal,
          connectorTheme: const ConnectorThemeData(
            thickness: 3,
          ),
        ),
        builder: TimelineTileBuilder.connected(
          itemCount: OrderStatus.values.length,
          itemExtentBuilder: (_, __) => 95,

          connectorBuilder: (_, index, __) {
            final completed = index < currentStatus.index;

            return SolidLineConnector(
              color: completed
                  ? Colors.green
                  : Colors.grey.shade300,
            );
          },

          indicatorBuilder: (_, index) {
            final status = OrderStatus.values[index];

            final completed = index < currentStatus.index;
            final current = index == currentStatus.index;

            if (current) {
              return _currentIndicator(status.icon);
            }

            return _indicator(
              completed,
              status.icon,
            );
          },

          contentsBuilder: (_, index) {
            final status = OrderStatus.values[index];

            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                status.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _currentIndicator(IconData icon) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Colors.green,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.4),
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 18,
      ),
    )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
      begin: const Offset(1, 1),
      end: const Offset(1.15, 1.15),
      duration: 900.ms,
    );
  }

  Widget _indicator(
      bool completed,
      IconData icon,
      ) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.grey.shade200,
        border: Border.all(
          color: completed
              ? Colors.green
              : Colors.grey,
        ),
      ),
      child: Icon(
        completed ? Icons.check : icon,
        size: 16,
        color: completed
            ? Colors.green
            : Colors.grey,
      ),
    );
  }
}