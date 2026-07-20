import 'package:flutter/material.dart';

/// AppBreakpoints - A complete responsive utility system for KSCOS.
/// 
/// This class provides standardized breakpoints, layout helpers, and 
/// extension methods to ensure the application scales gracefully across 
/// all screen sizes, orientations, and device types.
final class AppBreakpoints {
  AppBreakpoints._();

  // ====================================================
  // SCREEN BREAKPOINTS
  // ====================================================
  
  static const double mobile = 480.0;
  static const double tablet = 768.0;
  static const double desktop = 1024.0;
  static const double desktopLarge = 1440.0;

  // ====================================================
  // RESPONSIVE LAYOUT HELPERS
  // ====================================================

  /// Returns true if the screen is a mobile device (portrait or small landscape).
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < tablet;

  /// Returns true if the screen is a tablet device.
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= tablet &&
      MediaQuery.of(context).size.width < desktop;

  /// Returns true if the screen is a desktop or large screen.
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktop;

  /// Returns true if the device is in landscape orientation.
  static bool isLandscape(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.landscape;

  // ====================================================
  // RESPONSIVE VALUE HELPERS
  // ====================================================

  /// Selects a value based on the current screen size.
  static T select<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width >= AppBreakpoints.desktop && desktop != null) return desktop;
    if (width >= AppBreakpoints.tablet && tablet != null) return tablet;
    return mobile;
  }

  /// Calculates a responsive width based on screen percentage, with limits.
  static double responsiveWidth(
    BuildContext context, {
    double? mobilePercent,
    double? tabletPercent,
    double? desktopPercent,
    double? maxWidth,
  }) {
    final width = MediaQuery.of(context).size.width;
    double percent;
    
    if (width >= AppBreakpoints.desktop) {
      percent = desktopPercent ?? 0.8;
    } else if (width >= AppBreakpoints.tablet) {
      percent = tabletPercent ?? 0.9;
    } else {
      percent = mobilePercent ?? 1.0;
    }

    final calculatedWidth = width * percent;
    if (maxWidth != null && calculatedWidth > maxWidth) return maxWidth;
    return calculatedWidth;
  }

  // ====================================================
  // ADAPTIVE GRID HELPERS
  // ====================================================

  /// Calculates the number of cross-axis items for a responsive grid.
  static int getGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= desktop) return 4;
    if (width >= tablet) return 3;
    return 2;
  }

  // ====================================================
  // SAFE AREA & SPACING UTILITIES
  // ====================================================

  static double topPadding(BuildContext context) =>
      MediaQuery.of(context).padding.top;

  static double bottomPadding(BuildContext context) =>
      MediaQuery.of(context).padding.bottom;

  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
}

// ====================================================
// EXTENSION METHODS
// ====================================================

extension ResponsiveExtension on BuildContext {
  /// Returns the current screen width.
  double get width => MediaQuery.of(this).size.width;

  /// Returns the current screen height.
  double get height => MediaQuery.of(this).size.height;

  /// Returns true if the device is a phone/mobile.
  bool get isMobile => AppBreakpoints.isMobile(this);

  /// Returns true if the device is a tablet.
  bool get isTablet => AppBreakpoints.isTablet(this);

  /// Returns true if the device is a desktop.
  bool get isDesktop => AppBreakpoints.isDesktop(this);

  /// Selects a value based on the current screen size.
  T responsive<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) =>
      AppBreakpoints.select(
        this,
        mobile: mobile,
        tablet: tablet,
        desktop: desktop,
      );
}

// ====================================================
// RESPONSIVE LAYOUT BUILDER
// ====================================================

/// A widget that builds different layouts based on screen size.
class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    if (context.isDesktop && desktop != null) return desktop!;
    if (context.isTablet && tablet != null) return tablet!;
    return mobile;
  }
}
