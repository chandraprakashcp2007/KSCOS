import 'package:flutter/material.dart';
import '../../models/delivery_partner_model.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DeliveryPartnerCard extends StatelessWidget {
  final DeliveryPartner partner;

  const DeliveryPartnerCard({super.key, required this.partner});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(partner.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text('Staff ID: ${partner.staffId}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 16),
                    Text(' ${partner.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    _buildOnlineStatus(),
                  ],
                ),
              ],
            ),
          ),
          _buildActionButtons(),
        ],
      ),
    ).animate().slideX(begin: 1, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundImage: NetworkImage(partner.imageUrl),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOnlineStatus() {
    return Row(
      children: [
        const Icon(Icons.flash_on, color: Colors.green, size: 14),
        const SizedBox(width: 4),
        Text('Online', style: TextStyle(color: Colors.green[700], fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _ActionButton(icon: Icons.chat_bubble_outline, color: Colors.blue, onTap: () {}),
        const SizedBox(width: 8),
        _ActionButton(icon: Icons.phone_in_talk, color: Colors.green, onTap: () {}),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
