import 'package:flutter/material.dart';

// ====================================================
// DOCUMENTATION
// ====================================================

/// KSCOS Fade Animation Library
/// 
/// A comprehensive, production-ready toolkit for fade-based animations.
/// This library provides reusable widgets, extensions, and builders
/// optimized for performance and Material 3 design standards.
///
/// Features:
/// - Self-contained and dependency-free.
/// - Respects reduced motion settings.
/// - Optimized for 60 FPS.
/// - Clean Architecture & SOLID principles.

// ====================================================
// ANIMATION CONSTANTS
// ====================================================

final class FadeConstants {
  FadeConstants._();

  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 600);
  
  static const Curve curveIn = Curves.easeIn;
  static const Curve curveOut = Curves.easeOut;
  static const Curve curveInOut = Curves.easeInOut;
  static const Curve curveEntrance = Curves.decelerate;
}

// ====================================================
// EXTENSIONS
// ====================================================

extension FadeWidgetExtension on Widget {
  /// Adds a simple fade-in effect to the widget.
  Widget fadeIn({
    Duration duration = FadeConstants.durationNormal,
    Curve curve = FadeConstants.curveEntrance,
    double delay = 0,
  }) =>
      FadeIn(
        duration: duration,
        curve: curve,
        delay: delay,
        child: this,
      );

  /// Adds a fade-and-scale effect.
  Widget fadeScale({
    Duration duration = FadeConstants.durationNormal,
    Curve curve = Curves.easeOutBack,
    double begin = 0.8,
  }) =>
      FadeScale(
        duration: duration,
        curve: curve,
        begin: begin,
        child: this,
      );

  /// Adds a visibility animator.
  Widget fadeVisibility({
    required bool visible,
    Duration duration = FadeConstants.durationNormal,
  }) =>
      AnimatedVisibility(
        visible: visible,
        duration: duration,
        child: this,
      );
}

// ====================================================
// REUSABLE WIDGETS
// ====================================================

/// A widget that fades its child in from 0 to 1 opacity.
class FadeIn extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final double delay;

  const FadeIn({
    super.key,
    required this.child,
    this.duration = FadeConstants.durationNormal,
    this.curve = FadeConstants.curveEntrance,
    this.delay = 0,
  });

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve),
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
      child: widget.child,
    );
  }
}

/// A widget that handles entrance and exit visibility with a fade.
class AnimatedVisibility extends StatelessWidget {
  final bool visible;
  final Widget child;
  final Duration duration;
  final Curve curve;

  const AnimatedVisibility({
    super.key,
    required this.visible,
    required this.child,
    this.duration = FadeConstants.durationNormal,
    this.curve = FadeConstants.curveInOut,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: duration,
      curve: curve,
      child: visible ? child : const SizedBox.shrink(),
    );
  }
}

/// Fades and scales the child widget.
class FadeScale extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final double begin;

  const FadeScale({
    super.key,
    required this.child,
    this.duration = FadeConstants.durationNormal,
    this.curve = Curves.easeOutBack,
    this.begin = 0.8,
  });

  @override
  State<FadeScale> createState() => _FadeScaleState();
}

class _FadeScaleState extends State<FadeScale> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.65, curve: Curves.easeIn)),
    );
    _scale = Tween<double>(begin: widget.begin, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

/// A premium list item fade animation.
class FadeListItem extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration duration;

  const FadeListItem({
    super.key,
    required this.index,
    required this.child,
    this.duration = FadeConstants.durationNormal,
  });

  @override
  Widget build(BuildContext context) {
    return FadeIn(
      delay: index * 0.05,
      duration: duration,
      child: child,
    );
  }
}

/// A simple pulse animation.
class PulseFade extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const PulseFade({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 2),
  });

  @override
  State<PulseFade> createState() => _PulseFadeState();
}

class _PulseFadeState extends State<PulseFade> with SingleTickerProviderStateMixin {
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
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1.0).animate(_controller),
      child: widget.child,
    );
  }
}

/// Animated switcher specifically for fading between two widgets.
class FadeSwitcher extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const FadeSwitcher({
    super.key,
    required this.child,
    this.duration = FadeConstants.durationNormal,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: child,
    );
  }
}
