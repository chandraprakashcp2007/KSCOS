import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EmptyNotification extends StatelessWidget {
  const EmptyNotification({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.network(
            'https://assets9.lottiefiles.com/packages/lf20_rc6789nd.json', // Coffee/Peaceful animation
            height: 250,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.coffee, size: 100, color: Colors.brown),
          ),
          const SizedBox(height: 20),
          const Text(
            "Everything is peaceful ☕",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.5, end: 0),
        ],
      ),
    );
  }
}
