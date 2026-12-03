import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Machined "Solid Edge" Surface for KSCOS Luxe Component Language
///
/// Features:
/// - Crisp beveled corners with consistent radii (16 / 24 / 28)
/// - 0.5px hairline machined border
/// - Subtle top-edge inner highlight mimicking precision hardware
/// - Deep soft contact shadow for physical separation
class LuxeSurface extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final bool showTopHighlight;
  final bool showShadow;
  final double? width;
  final double? height;

  const LuxeSurface({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.backgroundColor = AppColors.charcoalCard,
    this.borderColor,
    this.borderWidth = 0.8,
    this.showTopHighlight = true,
    this.showShadow = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = borderColor ?? AppColors.surfaceBorder;

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: effectiveBorderColor, width: borderWidth),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - borderWidth),
        child: Stack(
          children: [
            // 1. Subtle top-edge inner highlight simulating machined metal edge
            if (showTopHighlight)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 1.0,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0x33FFFFFF),
                        Color(0x55FFFFFF),
                        Color(0x33FFFFFF),
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.2, 0.5, 0.8, 1.0],
                    ),
                  ),
                ),
              ),

            // 2. Child content
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}
