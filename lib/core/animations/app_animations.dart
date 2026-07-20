import 'package:flutter/material.dart';
import 'dart:math' as math;

/// AppAnimations - A high-performance, centralized animation foundation for KSCOS.
///
/// This class provides standardized durations, curves, presets, and reusable
/// animation builders to ensure a premium, cohesive motion experience across
/// the entire application.
final class AppAnimations {
  AppAnimations._();

  // ====================================================
  // ANIMATION DURATIONS
  // ====================================================

  static const Duration instant = Duration.zero;
  static const Duration veryFast = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration verySlow = Duration(milliseconds: 900);
  static const Duration extraSlow = Duration(milliseconds: 1200);

  // ====================================================
  // STANDARDIZED CONSTANTS
  // ====================================================

  static const Duration defaultDuration = normal;
  static const Duration fastDuration = fast;
  static const Duration slowDuration = slow;
  static const Duration pageTransitionDuration = normal;
  static const Duration cardAnimationDuration = slow;
  static const Duration buttonAnimationDuration = veryFast;
  static const Duration dialogAnimationDuration = normal;
  static const Duration snackbarAnimationDuration = slow;

  // ====================================================
  // ANIMATION CURVES
  // ====================================================

  static const Curve linear = Curves.linear;
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve decelerate = Curves.decelerate;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve bounce = Curves.bounceOut;
  static const Curve elastic = Curves.elasticOut;
  static const Curve overshoot = Curves.easeOutBack;
  static const Curve spring = Curves.fastLinearToSlowEaseIn;

  // ====================================================
  // REUSABLE ANIMATION BUILDERS
  // ====================================================

  /// Simple fade transition.
  static Widget fade({
    required Widget child,
    required Animation<double> animation,
    Curve curve = easeInOut,
  }) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: curve),
      child: child,
    );
  }

  /// Slide transition from a specific offset.
  static Widget slide({
    required Widget child,
    required Animation<double> animation,
    Offset begin = const Offset(0, 0.1),
    Curve curve = fastOutSlowIn,
  }) {
    return SlideTransition(
      position: Tween<Offset>(begin: begin, end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: curve),
      ),
      child: child,
    );
  }

  /// Scale transition.
  static Widget scale({
    required Widget child,
    required Animation<double> animation,
    double begin = 0.8,
    Curve curve = overshoot,
  }) {
    return ScaleTransition(
      scale: Tween<double>(begin: begin, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: curve),
      ),
      child: child,
    );
  }

  // ====================================================
  // REUSABLE ANIMATION WIDGETS
  // ====================================================

  /// A pulsing animation effect for highlight states.
  static Widget pulse({
    required Widget child,
    Duration duration = slow,
    double scale = 1.05,
  }) {
    return _RepeatingAnimation(
      duration: duration,
      builder: (context, controller) {
        return ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: scale).animate(
            CurvedAnimation(parent: controller, curve: easeInOut),
          ),
          child: child,
        );
      },
    );
  }

  /// A floating effect for premium card elements.
  static Widget floating({
    required Widget child,
    Duration duration = extraSlow,
    double offset = 8.0,
  }) {
    return _RepeatingAnimation(
      duration: duration,
      builder: (context, controller) {
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, math.sin(controller.value * 2 * math.pi) * offset),
              child: child,
            );
          },
          child: child,
        );
      },
    );
  }

  // ====================================================
  // PAGE TRANSITIONS
  // ====================================================

  static Route<T> fadeRoute<T>(Widget page, {RouteSettings? settings}) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: normal,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return fade(child: child, animation: animation);
      },
    );
  }

  static Route<T> slideUpRoute<T>(Widget page, {RouteSettings? settings}) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: normal,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return slide(
          child: child,
          animation: animation,
          begin: const Offset(0, 1),
          curve: fastOutSlowIn,
        );
      },
    );
  }

  // ====================================================
  // SHIMMER / SKELETON HELPERS
  // ====================================================

  static Widget skeleton({
    required double width,
    required double height,
    double borderRadius = 8.0,
  }) {
    return _ShimmerEffect(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  // ====================================================
  // EXTENSIONS
  // ====================================================
}

// ====================================================
// PRIVATE UTILITIES
// ====================================================

class _RepeatingAnimation extends StatefulWidget {
  final Widget Function(BuildContext, AnimationController) builder;
  final Duration duration;

  const _RepeatingAnimation({required this.builder, required this.duration});

  @override
  State<_RepeatingAnimation> createState() => _RepeatingAnimationState();
}

class _RepeatingAnimationState extends State<_RepeatingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

class _ShimmerEffect extends StatefulWidget {
  final Widget child;
  const _ShimmerEffect({required this.child});

  @override
  State<_ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<_ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFFEBEBF4),
                Color(0xFFF4F4F4),
                Color(0xFFEBEBF4),
              ],
              stops: const [0.1, 0.3, 0.4],
              transform: _ShimmerGradientTransform(_controller.value),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _ShimmerGradientTransform extends GradientTransform {
  final double percent;
  const _ShimmerGradientTransform(this.percent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (percent - 0.5) * 2, 0, 0);
  }
}

extension AppAnimationExtension on Widget {
  /// Wraps the widget with a fade-in entrance.
  Widget fadeIn({Duration duration = AppAnimations.normal, Curve curve = Curves.easeOut}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: curve,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: this,
    );
  }

  /// Adds a subtle pulse effect.
  Widget pulse({Duration duration = AppAnimations.slow, double scale = 1.05}) =>
      AppAnimations.pulse(child: this, duration: duration, scale: scale);
}
