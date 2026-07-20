import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kscos/widgets/animated_bell.dart';

class NotificationHeader extends StatelessWidget {
  final VoidCallback onClearAll;

  const NotificationHeader({super.key, required this.onClearAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const AnimatedBell(),
          Column(
            children: [
              const Text(
                "KSCOS Notifications",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Your Smart Campus Assistant",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ).animate().slideY(begin: -1, end: 0, duration: 500.ms),
          TextButton(
            onPressed: onClearAll,
            child: const Text(
              "Clear All",
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
