import 'package:flutter/material.dart';

// ====================================================
// DOCUMENTATION
// ====================================================

/// KSCOS Hero Animation Library
/// 
/// A production-ready toolkit for Hero transitions.
/// Hero animations connect disparate screens by morphing widgets 
/// during navigation, creating a high-end, cohesive user experience.

// ====================================================
// ANIMATION CONSTANTS
// ====================================================

final class HeroConstants {
  HeroConstants._();

  static const Duration durationDefault = Duration(milliseconds: 500);
  static const Duration durationFast = Duration(milliseconds: 300);
  
  static const Curve curveDefault = Curves.fastOutSlowIn;
}

// ====================================================
// EXTENSIONS
// ====================================================

extension HeroWidgetExtension on Widget {
  /// Wraps the widget in a [Hero] tag.
  Widget hero(Object tag) => Hero(
        tag: tag,
        child: this,
      );

  /// Wraps the widget in a [Hero] with custom flight behavior.
  Widget heroPremium(
    Object tag, {
    HeroFlightShuttleBuilder? flightShuttleBuilder,
    CreateRectTween? createRectTween,
  }) =>
      Hero(
        tag: tag,
        flightShuttleBuilder: flightShuttleBuilder,
        createRectTween: createRectTween,
        child: this,
      );
}

// ====================================================
// REUSABLE WIDGETS
// ====================================================

/// A premium Hero widget that provides a smooth curve during transition.
class AppHero extends StatelessWidget {
  final Object tag;
  final Widget child;
  final bool enabled;

  const AppHero({
    super.key,
    required this.tag,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Hero(
      tag: tag,
      createRectTween: (Rect? begin, Rect? end) {
        return MaterialRectArcTween(begin: begin, end: end);
      },
      child: Material(
        color: Colors.transparent,
        type: MaterialType.transparency,
        child: child,
      ),
    );
  }
}

/// A Hero specifically designed for Images to ensure smooth scaling.
class ImageHero extends StatelessWidget {
  final Object tag;
  final Widget image;
  final double? borderRadius;

  const ImageHero({
    super.key,
    required this.tag,
    required this.image,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (
        BuildContext flightContext,
        Animation<double> animation,
        HeroFlightDirection flightDirection,
        BuildContext fromHeroContext,
        BuildContext toHeroContext,
      ) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(
                borderRadius ?? (12.0 * (1.0 - animation.value)),
              ),
              child: image,
            );
          },
        );
      },
      child: borderRadius != null
          ? ClipRRect(borderRadius: BorderRadius.circular(borderRadius!), child: image)
          : image,
    );
  }
}

/// A Hero that maintains a specific text style during transition.
class TextHero extends StatelessWidget {
  final Object tag;
  final String text;
  final TextStyle style;

  const TextHero({
    super.key,
    required this.tag,
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (
        BuildContext flightContext,
        Animation<double> animation,
        HeroFlightDirection flightDirection,
        BuildContext fromHeroContext,
        BuildContext toHeroContext,
      ) {
        return DefaultTextStyle(
          style: style,
          child: Text(text),
        );
      },
      child: Text(text, style: style),
    );
  }
}

// ====================================================
// HELPERS
// ====================================================

/// Helper to create a custom RectTween for non-linear movement.
class CustomRectTween extends RectTween {
  CustomRectTween({super.begin, super.end});

  @override
  Rect lerp(double t) {
    final curveValue = Curves.easeInOutBack.transform(t);
    return Rect.fromLTRB(
      lerpDouble(begin?.left, end?.left, curveValue)!,
      lerpDouble(begin?.top, end?.top, curveValue)!,
      lerpDouble(begin?.right, end?.right, curveValue)!,
      lerpDouble(begin?.bottom, end?.bottom, curveValue)!,
    );
  }

  double? lerpDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    a ??= 0.0;
    b ??= 0.0;
    return a + (b - a) * t;
  }
}
