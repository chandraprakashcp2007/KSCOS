import 'package:flutter/material.dart';

// ====================================================
// DOCUMENTATION
// ====================================================

/// KSCOS Slide Animation Library
/// 
/// A high-performance, production-ready toolkit for slide-based animations.
/// This library provides reusable widgets, extensions, and builders
/// to create fluid movement transitions across the application.

// ====================================================
// ANIMATION CONSTANTS
// ====================================================

final class SlideConstants {
  SlideConstants._();

  static const Duration durationNormal = Duration(milliseconds: 350);
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationSlow = Duration(milliseconds: 500);

  static const Curve curveDefault = Curves.easeOutQuart;
  static const Curve curveEntrance = Curves.fastOutSlowIn;
  static const Curve curveBounce = Curves.elasticOut;
}

// ====================================================
// EXTENSIONS
// ====================================================

extension SlideWidgetExtension on Widget {
  /// Slides the widget from a specific offset.
  Widget slide({
    Offset begin = const Offset(0, 0.1),
    Duration duration = SlideConstants.durationNormal,
    Curve curve = SlideConstants.curveDefault,
    double delay = 0,
  }) =>
      SlideIn(
        begin: begin,
        duration: duration,
        curve: curve,
        delay: delay,
        child: this,
      );

  /// Slides the widget from the bottom.
  Widget slideUp({double delay = 0, double distance = 0.2}) =>
      slide(begin: Offset(0, distance), delay: delay);

  /// Slides the widget from the top.
  Widget slideDown({double delay = 0, double distance = 0.2}) =>
      slide(begin: Offset(0, -distance), delay: delay);

  /// Slides the widget from the right.
  Widget slideLeft({double delay = 0, double distance = 0.2}) =>
      slide(begin: Offset(distance, 0), delay: delay);

  /// Slides the widget from the left.
  Widget slideRight({double delay = 0, double distance = 0.2}) =>
      slide(begin: Offset(-distance, 0), delay: delay);
}

// ====================================================
// REUSABLE WIDGETS
// ====================================================

/// A widget that slides from a [begin] offset to [Offset.zero].
class SlideIn extends StatefulWidget {
  final Widget child;
  final Offset begin;
  final Duration duration;
  final Curve curve;
  final double delay;
  final bool fade;

  const SlideIn({
    super.key,
    required this.child,
    this.begin = const Offset(0.0, 0.1),
    this.duration = SlideConstants.durationNormal,
    this.curve = SlideConstants.curveDefault,
    this.delay = 0,
    this.fade = true,
  });

  @override
  State<SlideIn> createState() => _SlideInState();
}

class _SlideInState extends State<SlideIn> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offset;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _offset = Tween<Offset>(begin: widget.begin, end: Offset.zero).animate(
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

    Widget current = SlideTransition(
      position: _offset,
      child: widget.child,
    );

    if (widget.fade) {
      current = FadeTransition(
        opacity: _opacity,
        child: current,
      );
    }

    return RepaintBoundary(child: current);
  }
}

/// A premium list item slide animation.
class SlideListItem extends StatelessWidget {
  final int index;
  final Widget child;
  final Offset begin;

  const SlideListItem({
    super.key,
    required this.index,
    required this.child,
    this.begin = const Offset(0.0, 0.3),
  });

  @override
  Widget build(BuildContext context) {
    return SlideIn(
      delay: index * 0.05,
      begin: begin,
      child: child,
    );
  }
}

/// A floating/hovering animation (e.g. for premium product cards).
class HoverSlide extends StatefulWidget {
  final Widget child;
  final Offset hoverOffset;
  final Duration duration;

  const HoverSlide({
    super.key,
    required this.child,
    this.hoverOffset = const Offset(0, -10),
    this.duration = const Duration(seconds: 2),
  });

  @override
  State<HoverSlide> createState() => _HoverSlideState();
}

class _HoverSlideState extends State<HoverSlide> with SingleTickerProviderStateMixin {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = Offset(
          widget.hoverOffset.dx * _controller.value,
          widget.hoverOffset.dy * _controller.value,
        );
        return Transform.translate(
          offset: offset,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// A slide-based animated switcher.
class SlideSwitcher extends StatelessWidget {
  final Widget child;
  final AxisDirection direction;
  final Duration duration;

  const SlideSwitcher({
    super.key,
    required this.child,
    this.direction = AxisDirection.up,
    this.duration = SlideConstants.durationNormal,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (Widget child, Animation<double> animation) {
        Offset begin;
        switch (direction) {
          case AxisDirection.up:
            begin = const Offset(0, 1);
            break;
          case AxisDirection.down:
            begin = const Offset(0, -1);
            break;
          case AxisDirection.left:
            begin = const Offset(1, 0);
            break;
          case AxisDirection.right:
            begin = const Offset(-1, 0);
            break;
        }

        final offsetAnimation = Tween<Offset>(begin: begin, end: Offset.zero).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offsetAnimation, child: child),
        );
      },
      child: child,
    );
  }
}
