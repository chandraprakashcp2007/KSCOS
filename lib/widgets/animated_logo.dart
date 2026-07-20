import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedLogo extends StatelessWidget {
  const AnimatedLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Hero(
          tag: 'app_logo',
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.greenAccent.withValues(alpha: 0.2),
                  blurRadius: 30,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Image.asset(
              "assets/images/kscos_logo.png",
              width: 100,
            ),
          ),
        )
            .animate()
            .scale(duration: 800.ms, curve: Curves.elasticOut)
            .rotate(begin: -0.1, end: 0, duration: 1000.ms)
            .shimmer(delay: 1.seconds, duration: 2.seconds),
        const SizedBox(height: 15),
        const Text(
          "KSCOS",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.5),
      ],
    );
  }
}
