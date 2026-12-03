import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../services/haptics_service.dart';
import '../theme/app_colors.dart';

enum LuxeButtonVariant {
  /// Signature Champagne Gold metallic gradient CTA
  gold,

  /// Machined graphite surface with top highlight
  graphite,

  /// High-contrast hairline outline button
  outline,

  /// Subtle text / ghost button
  ghost,
}

/// Spring-physics interactive button for KSCOS "Black & Gold Luxe" design
class LuxeButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? trailing;
  final LuxeButtonVariant variant;
  final bool isLoading;
  final double? width;
  final double height;
  final double borderRadius;

  const LuxeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.variant = LuxeButtonVariant.gold,
    this.isLoading = false,
    this.width,
    this.height = 50.0,
    this.borderRadius = 14.0,
  });

  @override
  State<LuxeButton> createState() => _LuxeButtonState();
}

class _LuxeButtonState extends State<LuxeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _springController;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _springController.dispose();
    super.dispose();
  }

  void _runSpring({required bool isDown}) {
    final double target = isDown ? 0.95 : 1.0;
    final double current = _springController.value.clamp(0.9, 1.0);

    const spring = SpringDescription(
      mass: 1.0,
      stiffness: 260.0,
      damping: 20.0,
    );

    final simulation = SpringSimulation(spring, current, target, 0.0);

    _springController.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;

    Decoration decoration;
    Color textColor;

    switch (widget.variant) {
      case LuxeButtonVariant.gold:
        decoration = BoxDecoration(
          gradient: isEnabled
              ? AppColors.goldButtonGradient
              : const LinearGradient(
                  colors: [Color(0xFF4B4533), Color(0xFF383324)],
                ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        );
        textColor = isEnabled
            ? const Color(0xFF141208)
            : AppColors.textTertiary;
        break;

      case LuxeButtonVariant.graphite:
        decoration = BoxDecoration(
          color: AppColors.charcoalElevated,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: AppColors.surfaceBorder, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        );
        textColor = AppColors.textPrimary;
        break;

      case LuxeButtonVariant.outline:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: isEnabled ? AppColors.goldPrimary : AppColors.surfaceBorder,
            width: 1.2,
          ),
        );
        textColor = isEnabled
            ? AppColors.goldChampagne
            : AppColors.textTertiary;
        break;

      case LuxeButtonVariant.ghost:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        );
        textColor = AppColors.textSecondary;
        break;
    }

    return GestureDetector(
      onTapDown: isEnabled
          ? (_) {
              _runSpring(isDown: true);
              HapticsService.lightImpact();
            }
          : null,
      onTapUp: isEnabled
          ? (_) {
              _runSpring(isDown: false);
            }
          : null,
      onTapCancel: isEnabled
          ? () {
              _runSpring(isDown: false);
            }
          : null,
      onTap: isEnabled ? widget.onPressed : null,
      child: AnimatedBuilder(
        animation: _springController,
        builder: (context, child) {
          final scale = _springController.isAnimating
              ? _springController.value.clamp(0.92, 1.0)
              : 1.0;
          return Transform.scale(scale: scale, child: child);
        },
        child: Container(
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: decoration,
          alignment: Alignment.center,
          child: widget.isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(textColor),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 18, color: textColor),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: textColor,
                        ),
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 8),
                      widget.trailing!,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
