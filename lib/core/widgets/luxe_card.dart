import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../services/haptics_service.dart';
import '../theme/app_colors.dart';

/// Machined tactile card for KSCOS "Black & Gold Luxe"
class LuxeCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final bool isSelected;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? width;
  final double? height;

  const LuxeCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 18.0,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.isSelected = false,
    this.backgroundColor,
    this.borderColor,
    this.width,
    this.height,
  });

  @override
  State<LuxeCard> createState() => _LuxeCardState();
}

class _LuxeCardState extends State<LuxeCard>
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
    if (widget.onTap == null) return;
    final double target = isDown ? 0.975 : 1.0;
    final double current = _springController.value.clamp(0.95, 1.0);

    const spring = SpringDescription(
      mass: 1.0,
      stiffness: 280.0,
      damping: 22.0,
    );

    final simulation = SpringSimulation(spring, current, target, 0.0);
    _springController.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBorder = widget.isSelected
        ? AppColors.goldPrimary
        : (widget.borderColor ?? AppColors.surfaceBorder);

    final effectiveBackground =
        widget.backgroundColor ??
        (widget.isSelected
            ? AppColors.charcoalElevated
            : AppColors.charcoalCard);

    return GestureDetector(
      onTapDown: widget.onTap != null
          ? (_) {
              _runSpring(isDown: true);
              HapticsService.lightImpact();
            }
          : null,
      onTapUp: widget.onTap != null ? (_) => _runSpring(isDown: false) : null,
      onTapCancel: widget.onTap != null
          ? () => _runSpring(isDown: false)
          : null,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _springController,
        builder: (context, child) {
          final scale = _springController.isAnimating
              ? _springController.value.clamp(0.95, 1.0)
              : 1.0;
          return Transform.scale(scale: scale, child: child);
        },
        child: Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          decoration: BoxDecoration(
            color: effectiveBackground,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: effectiveBorder,
              width: widget.isSelected ? 1.4 : 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? AppColors.goldPrimary.withValues(alpha: 0.16)
                    : Colors.black.withValues(alpha: 0.35),
                blurRadius: widget.isSelected ? 20 : 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius - 0.8),
            child: Stack(
              children: [
                // Top inner hairline highlight
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          widget.isSelected
                              ? AppColors.goldChampagne.withValues(alpha: 0.6)
                              : const Color(0x33FFFFFF),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(padding: widget.padding, child: widget.child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
