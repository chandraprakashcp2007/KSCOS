import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class LiveMap extends StatelessWidget {
  const LiveMap({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
        ],
      ),
      child: Stack(
        children: [
          _buildMapBackground(),
          _buildRoute(),
          _buildDeliveryIcon(),
          _buildDestinationMarker(),
          _buildMapLabels(),
        ],
      ),
    );
  }

  Widget _buildMapBackground() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Image.network(
        'https://api.mapbox.com/styles/v1/mapbox/light-v10/static/80.4900,11.5100,15,0/600x250?access_token=YOUR_MAPBOX_TOKEN_PLACEHOLDER',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey[200],
          child: const Center(child: Text('Interactive Campus Map')),
        ),
      ),
    );
  }

  Widget _buildRoute() {
    return CustomPaint(
      painter: RoutePainter(),
      size: Size.infinite,
    );
  }

  Widget _buildDeliveryIcon() {
    return Positioned(
      left: 100,
      top: 150,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
        ),
        child: const Icon(Icons.delivery_dining, color: Colors.green, size: 24),
      ).animate(onPlay: (c) => c.repeat()).move(
            begin: const Offset(0, 0),
            end: const Offset(50, -30),
            duration: 5.seconds,
            curve: Curves.easeInOut,
          ),
    );
  }

  Widget _buildDestinationMarker() {
    return const Positioned(
      right: 40,
      top: 60,
      child: Icon(Icons.location_on, color: Colors.redAccent, size: 32),
    ).animate(onPlay: (c) => c.repeat()).moveY(begin: 0, end: -10, duration: 800.ms, curve: Curves.easeInOut).then().moveY(begin: -10, end: 0);
  }

  Widget _buildMapLabels() {
    return const Stack(
      children: [
        Positioned(left: 20, top: 20, child: _MapLabel(text: 'Main Canteen')),
        Positioned(right: 80, bottom: 40, child: _MapLabel(text: 'Block C')),
      ],
    );
  }
}

class _MapLabel extends StatelessWidget {
  final String text;
  const _MapLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

class RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.5)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(50, 200)
      ..quadraticBezierTo(100, 180, 150, 220)
      ..quadraticBezierTo(200, 150, 250, 100);

    // Draw dotted line
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
