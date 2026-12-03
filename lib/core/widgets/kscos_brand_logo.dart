import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Signature "Black & Gold Luxe" Brand Logo for KSCOS
///
/// Features:
/// 1. Precision vector Chef Crown emblem with majestic peak flourishes and jewel arches
/// 2. Metallic champagne-gold foil shimmer sweep across crown peaks
/// 3. KSCOS bold modern wordmark with champagne gold gradient
/// 4. Curved/Badged KIOT identity ribbon
/// 5. "Enjoy Your Food" culinary tagline with serif styling
class KscosBrandLogo extends StatelessWidget {
  final double size;
  final Color primaryColor;
  final Color accentColor;
  final bool showTagline;
  final bool showKiotBadge;
  final double animationProgress;
  final double shimmerOffset;

  const KscosBrandLogo({
    super.key,
    this.size = 120,
    this.primaryColor = AppColors.brandPureWhite,
    this.accentColor = AppColors.goldPrimary,
    this.showTagline = true,
    this.showKiotBadge = true,
    this.animationProgress = 1.0,
    this.shimmerOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Vector Chef Crown Symbol with Metallic Foil Sweep
        SizedBox(
          width: size,
          height: size * 0.72,
          child: CustomPaint(
            painter: _ChefCrownPainter(
              color: primaryColor,
              accentColor: accentColor,
              progress: animationProgress,
              shimmerOffset: shimmerOffset,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // KSCOS Wordmark with modern kerning & Gold Gradient Shader
        ShaderMask(
          shaderCallback: (bounds) {
            return AppColors.goldMetallicGradient.createShader(bounds);
          },
          child: Text(
            'KSCOS',
            style: TextStyle(
              fontSize: size * 0.28,
              fontWeight: FontWeight.w900,
              letterSpacing: 6.0,
              color: Colors.white,
              fontFamily: 'sans-serif',
              height: 1.0,
            ),
          ),
        ),

        if (showKiotBadge) ...[
          const SizedBox(height: 8),
          // Curved KIOT Campus Super App Identity Ribbon
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.charcoalElevated.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.goldPrimary.withValues(alpha: 0.35),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.goldPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'KIOT CAMPUS SUPER APP',
                  style: TextStyle(
                    fontSize: math.max(9.0, size * 0.08),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: AppColors.goldChampagne,
                  ),
                ),
              ],
            ),
          ),
        ],

        if (showTagline) ...[
          const SizedBox(height: 10),
          // "Enjoy Your Food" Tagline
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDividerLine(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'Enjoy Your Food',
                  style: TextStyle(
                    fontSize: math.max(12.0, size * 0.11),
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: AppColors.goldChampagne,
                    fontFamily: 'serif',
                  ),
                ),
              ),
              _buildDividerLine(),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDividerLine() {
    return Container(
      width: 24,
      height: 1,
      color: AppColors.goldPrimary.withValues(alpha: 0.4),
    );
  }
}

/// CustomPainter rendering the bespoke Chef Crown emblem with metallic foil shimmer
class _ChefCrownPainter extends CustomPainter {
  final Color color;
  final Color accentColor;
  final double progress;
  final double shimmerOffset;

  _ChefCrownPainter({
    required this.color,
    required this.accentColor,
    required this.progress,
    required this.shimmerOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final double w = size.width;
    final double h = size.height;

    // Canvas scaling based on animation progress
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.scale(progress);
    canvas.translate(-w / 2, -h / 2);

    // 1. Crown Arch Base (Headband)
    final Paint bandPaint = Paint()
      ..color = AppColors.goldPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final Paint linePaint = Paint()
      ..color = AppColors.goldChampagne
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final Path bandPath = Path();
    final double bandY = h * 0.88;
    bandPath.moveTo(w * 0.18, bandY);
    bandPath.quadraticBezierTo(w * 0.5, bandY + 4, w * 0.82, bandY);
    canvas.drawPath(bandPath, bandPaint);

    // Secondary lower band curve
    final Path lowerBandPath = Path();
    lowerBandPath.moveTo(w * 0.24, bandY + 6);
    lowerBandPath.quadraticBezierTo(w * 0.5, bandY + 10, w * 0.76, bandY + 6);
    canvas.drawPath(lowerBandPath, linePaint);

    // 2. Chef Hat Clouds merging with Crown Peaks
    final Path crownPath = Path();
    crownPath.moveTo(w * 0.18, bandY - 2);

    // Left flare
    crownPath.cubicTo(
      w * 0.12,
      h * 0.65,
      w * 0.14,
      h * 0.42,
      w * 0.22,
      h * 0.38,
    );

    // Mid-left valley & peak
    crownPath.cubicTo(
      w * 0.28,
      h * 0.48,
      w * 0.32,
      h * 0.26,
      w * 0.38,
      h * 0.20,
    );

    // Center tall peak (Grand Crown Peak)
    crownPath.cubicTo(
      w * 0.44,
      h * 0.32,
      w * 0.46,
      h * 0.08,
      w * 0.50,
      h * 0.06,
    );

    // Mid-right peak
    crownPath.cubicTo(
      w * 0.54,
      h * 0.08,
      w * 0.56,
      h * 0.32,
      w * 0.62,
      h * 0.20,
    );

    // Right valley & peak
    crownPath.cubicTo(
      w * 0.68,
      h * 0.26,
      w * 0.72,
      h * 0.48,
      w * 0.78,
      h * 0.38,
    );

    // Right flare down to base
    crownPath.cubicTo(
      w * 0.86,
      h * 0.42,
      w * 0.88,
      h * 0.65,
      w * 0.82,
      bandY - 2,
    );

    // Close along bottom curve
    crownPath.quadraticBezierTo(w * 0.5, bandY + 2, w * 0.18, bandY - 2);
    crownPath.close();

    // Metallic Foil Shimmer Gradient
    final Rect bounds = Rect.fromLTWH(0, 0, w, h);
    final Paint crownPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [
          Color(0xFFFFF9E6),
          Color(0xFFF3E5AB),
          Color(0xFFD4AF37),
          Color(0xFFA67C00),
          Color(0xFFE5C158),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(bounds);

    canvas.drawPath(crownPath, crownPaint);

    // 3. Chef Pleat Inner Lines (Fine fluting)
    final Paint pleatPaint = Paint()
      ..color = AppColors.obsidianCanvas.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Center pleat
    final Path centerPleat = Path()
      ..moveTo(w * 0.5, h * 0.22)
      ..lineTo(w * 0.5, bandY - 6);
    canvas.drawPath(centerPleat, pleatPaint);

    // Left pleat
    final Path leftPleat = Path()
      ..moveTo(w * 0.38, h * 0.34)
      ..quadraticBezierTo(w * 0.39, h * 0.55, w * 0.36, bandY - 6);
    canvas.drawPath(leftPleat, pleatPaint);

    // Right pleat
    final Path rightPleat = Path()
      ..moveTo(w * 0.62, h * 0.34)
      ..quadraticBezierTo(w * 0.61, h * 0.55, w * 0.64, bandY - 6);
    canvas.drawPath(rightPleat, pleatPaint);

    // 4. Jewels atop the 3 primary peaks with ambient glow
    final Paint jewelGlowPaint = Paint()
      ..color = AppColors.goldChampagne.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    final Paint jewelPaint = Paint()
      ..color = AppColors.goldChampagne
      ..style = PaintingStyle.fill;

    // Center diamond/jewel
    canvas.drawCircle(Offset(w * 0.5, h * 0.06), 5.0, jewelGlowPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.06), 3.5, jewelPaint);

    // Left peak jewel
    canvas.drawCircle(Offset(w * 0.38, h * 0.20), 4.0, jewelGlowPaint);
    canvas.drawCircle(Offset(w * 0.38, h * 0.20), 2.8, jewelPaint);

    // Right peak jewel
    canvas.drawCircle(Offset(w * 0.62, h * 0.20), 4.0, jewelGlowPaint);
    canvas.drawCircle(Offset(w * 0.62, h * 0.20), 2.8, jewelPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChefCrownPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.shimmerOffset != shimmerOffset;
  }
}
