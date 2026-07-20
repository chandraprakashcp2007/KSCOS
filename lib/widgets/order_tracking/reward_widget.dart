import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_constants.dart';

class RewardWidget extends StatelessWidget {
  final int coins;
  final int xp;
  const RewardWidget({super.key, required this.coins, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF334155)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildRewardItem(
            Icons.monetization_on,
            "Campus Coins",
            "+$coins",
            Colors.amber,
          ),
          Container(width: 1, height: 40, color: Colors.white10),
          _buildRewardItem(
            Icons.auto_awesome,
            "XP Points",
            "+$xp",
            Colors.lightBlueAccent,
          ),
          Container(width: 1, height: 40, color: Colors.white10),
          _buildRewardItem(
            Icons.military_tech,
            "Next Level",
            "Gold III",
            Colors.purpleAccent,
          ),
        ],
      ),
    ).animate().slideY(begin: 0.2, end: 0, duration: 600.ms).fadeIn();
  }

  Widget _buildRewardItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
      ],
    );
  }
}
