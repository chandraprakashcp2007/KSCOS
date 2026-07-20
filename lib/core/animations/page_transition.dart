import 'package:flutter/material.dart';
import 'package:kscos/core/animations/app_animations.dart';

/// Defines the available types of page transitions in the KSCOS application.
enum AppTransitionType {
  fade,
  slideLeft,
  slideRight,
  slideTop,
  slideBottom,
  scale,
  rotation,
  zoom,
  sharedAxis,
  fadeThrough,
}

/// A premium, production-ready utility class for generating page transitions.
///
/// This class handles all navigation animations to ensure a consistent Material 3
/// motion experience across the entire system.
final class AppPageTransitions {
  AppPageTransitions._();

  /// Builds a [Route] with the specified transition type.
  static Route<dynamic> buildTransition({
    required Widget page,
    required AppTransitionType type,
    Duration? duration,
    Curve? curve,
    RouteSettings? settings,
  }) {
    final effectiveDuration = duration ?? AppAnimations.pageTransitionDuration;
    final effectiveCurve = curve ?? AppAnimations.fastOutSlowIn;

    switch (type) {
      case AppTransitionType.fade:
        return fadeRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.slideLeft:
        return slideLeftRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.slideRight:
        return slideRightRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.slideTop:
        return slideTopRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.slideBottom:
        return slideBottomRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.scale:
        return scaleRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.rotation:
        return rotationRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.zoom:
        return zoomRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.sharedAxis:
        return sharedAxisRoute(page, effectiveDuration, effectiveCurve, settings);
      case AppTransitionType.fadeThrough:
        return fadeThroughRoute(page, effectiveDuration, effectiveCurve, settings);
    }
  }

  // MARK: - Specific Route Builders

  static PageRouteBuilder fadeRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = Curves.linear,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildFade(animation, curve, child),
    );
  }

  static PageRouteBuilder slideLeftRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = AppAnimations.fastOutSlowIn,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildSlide(animation, const Offset(1.0, 0.0), curve, child),
    );
  }

  static PageRouteBuilder slideRightRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = AppAnimations.fastOutSlowIn,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildSlide(animation, const Offset(-1.0, 0.0), curve, child),
    );
  }

  static PageRouteBuilder slideTopRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = AppAnimations.fastOutSlowIn,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildSlide(animation, const Offset(0.0, 1.0), curve, child),
    );
  }

  static PageRouteBuilder slideBottomRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = AppAnimations.fastOutSlowIn,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildSlide(animation, const Offset(0.0, -1.0), curve, child),
    );
  }

  static PageRouteBuilder scaleRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = AppAnimations.overshoot,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildScale(animation, curve, child),
    );
  }

  static PageRouteBuilder rotationRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = Curves.easeInOut,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildRotation(animation, curve, child),
    );
  }

  static PageRouteBuilder zoomRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = Curves.fastOutSlowIn,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return _buildFade(
          animation,
          curve,
          _buildScale(animation, curve, child, begin: 0.85),
        );
      },
    );
  }

  static PageRouteBuilder sharedAxisRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = AppAnimations.fastOutSlowIn,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildSharedAxis(animation, secondaryAnimation, child),
    );
  }

  static PageRouteBuilder fadeThroughRoute(
    Widget page, [
    Duration duration = AppAnimations.normal,
    Curve curve = Curves.easeInOut,
    RouteSettings? settings,
  ]) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: curve),
            ),
            child: child,
          ),
        );
      },
    );
  }

  // MARK: - Private Helpers

  static Widget _buildFade(Animation<double> animation, Curve curve, Widget child) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: curve),
      child: child,
    );
  }

  static Widget _buildSlide(
    Animation<double> animation,
    Offset begin,
    Curve curve,
    Widget child,
  ) {
    return SlideTransition(
      position: Tween<Offset>(begin: begin, end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: curve),
      ),
      child: child,
    );
  }

  static Widget _buildScale(
    Animation<double> animation,
    Curve curve,
    Widget child, {
    double begin = 0.0,
  }) {
    return ScaleTransition(
      scale: Tween<double>(begin: begin, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: curve),
      ),
      child: child,
    );
  }

  static Widget _buildRotation(Animation<double> animation, Curve curve, Widget child) {
    return RotationTransition(
      turns: Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: curve),
      ),
      child: child,
    );
  }

  static Widget _buildSharedAxis(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

/// Custom internal widget for Shared Axis transition to avoid package dependency.
class SharedAxisTransition extends StatelessWidget {
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  const SharedAxisTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.fastOutSlowIn)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
