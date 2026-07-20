import 'package:flutter/material.dart';

// ====================================================
// DOCUMENTATION
// ====================================================

/// KSCOS Scale Animation Library
/// 
/// A production-ready toolkit for scale and transform-based animations.
/// Optimized for premium visual feedback like button presses, 
/// dialog entries, and item focus.

// ====================================================
// ANIMATION CONSTANTS
// ====================================================

final class ScaleConstants {
  ScaleConstants._();

  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationSlow = Duration(milliseconds: 500);

  static const Curve curveOvershoot = Curves.easeOutBack;
  static const Curve curveSpring = Curves.elasticOut;
  static const Curve curveBounce = Curves.bounceOut;
}

// ====================================================
// EXTENSIONS
// ====================================================

extension ScaleWidgetExtension on Widget {
  /// Adds a scale-in effect.
  Widget scaleIn({
    double begin = 0.5,
    Duration duration = ScaleConstants.durationNormal,
    Curve curve = ScaleConstants.curveOvershoot,
    double delay = 0,
  }) =>
      ScaleIn(
        begin: begin,
        duration: duration,
        curve: curve,
        delay: delay,
        child: this,
      );

  /// Adds a subtle pulse on tap.
  Widget pressable({
    VoidCallback? onTap,
    double scale = 0.95,
  }) =>
      ScalePress(
        onTap: onTap,
        scale: scale,
        child: this,
      );
}

// ====================================================
// REUSABLE WIDGETS
// ====================================================

/// A widget that scales from [begin] to 1.0.
class ScaleIn extends StatefulWidget {
  final Widget child;
  final double begin;
  final Duration duration;
  final Curve curve;
  final double delay;

  const ScaleIn({
    super.key,
    required this.child,
    this.begin = 0.8,
    this.duration = ScaleConstants.durationNormal,
    this.curve = ScaleConstants.curveOvershoot,
    this.delay = 0,
  });

  @override
  State<ScaleIn> createState() => _ScaleInState();
}

class _ScaleInState extends State<ScaleIn> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _scale = Tween<double>(begin: widget.begin, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.5, curve: Curves.easeIn)),
    );

    if (widget.delay > 0) {
      Future.delayed(Duration(milliseconds: (widget.delay * 1000).round()), () {
        if (mounted) _controller.forward();
      });
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;

    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

/// A widget that provides a scale feedback when pressed.
class ScalePress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final Duration duration;

  const ScalePress({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.95,
    this.duration = const Duration(milliseconds: 100),
  });

  @override
  State<ScalePress> createState() => _ScalePressState();
}

class _ScalePressState extends State<ScalePress> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      lowerBound: widget.scale,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.animateTo(widget.scale, curve: Curves.easeOut),
      onTapUp: (_) => _controller.animateTo(1.0, curve: Curves.easeIn),
      onTapCancel: () => _controller.animateTo(1.0, curve: Curves.easeIn),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _controller,
        child: widget.child,
      ),
    );
  }
}

/// A looping pulse scale animation.
class PulseScale extends StatefulWidget {
  final Widget child;
  final double scale;
  final Duration duration;

  const PulseScale({
    super.key,
    required this.child,
    this.scale = 1.05,
    this.duration = const Duration(seconds: 2),
  });

  @override
  State<PulseScale> createState() => _PulseScaleState();
}

class _PulseScaleState extends State<PulseScale> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: widget.scale).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}

/// Animated switcher with scale transition.
class ScaleSwitcher extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const ScaleSwitcher({
    super.key,
    required this.child,
    this.duration = ScaleConstants.durationNormal,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: child,
    );
  }
}
