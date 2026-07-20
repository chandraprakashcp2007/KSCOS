import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedBell extends StatelessWidget {
  const AnimatedBell({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -0.1, end: 0.1),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value,
          child: child,
        );
      },
      onEnd: () {
        // This is a bit of a hack to make it loop with TweenAnimationBuilder
        // Better to use flutter_animate as we have it
      },
      child: const Icon(Icons.notifications_active_outlined, size: 28),
    ).animate(onPlay: (controller) => controller.repeat(reverse: true))
     .rotate(begin: -0.05, end: 0.05, duration: 1.seconds, curve: Curves.easeInOut);
  }
}
