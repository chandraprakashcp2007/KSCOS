import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedBackground extends StatelessWidget {
  const AnimatedBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xff020024),
                Color(0xff0F2027),
                Color(0xff203A43),
              ],
            ),
          ),
        ),
        // Floating Food Icons
        ...List.generate(6, (index) => _buildFloatingIcon(index)),
      ],
    );
  }

  Widget _buildFloatingIcon(int index) {
    final icons = ['☕', '🍔', '🍕', '🥤', '🍛', '🥪'];
    final alignments = [
      Alignment(-0.8, -0.6),
      Alignment(0.7, -0.8),
      Alignment(-0.5, 0.4),
      Alignment(0.8, 0.5),
      Alignment(0.2, -0.3),
      Alignment(-0.9, 0.9),
    ];
    
    return Align(
      alignment: alignments[index],
      child: Text(
        icons[index],
        style: const TextStyle(fontSize: 40),
      )
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(begin: 0, end: 20, duration: (2000 + (index * 500)).ms, curve: Curves.easeInOut)
          .fadeIn(duration: 1000.ms)
          .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.1, 1.1), duration: 2500.ms),
    );
  }
}
