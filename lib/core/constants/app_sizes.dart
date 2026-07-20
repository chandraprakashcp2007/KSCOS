import 'package:flutter/material.dart';

/// AppSizes - Centralized size registry for the KSCOS application.
/// 
/// This class defines base dimensions, component sizes, and responsive
/// breakpoints to ensure a consistent layout across different devices.
final class AppSizes {
  AppSizes._();

  // ====================================================
  // BASE DIMENSIONS
  // ====================================================
  
  static const double p4 = 4.0;
  static const double p8 = 8.0;
  static const double p12 = 12.0;
  static const double p16 = 16.0;
  static const double p20 = 20.0;
  static const double p24 = 24.0;
  static const double p32 = 32.0;
  static const double p40 = 40.0;
  static const double p48 = 48.0;
  static const double p64 = 64.0;

  // ====================================================
  // ICON SIZES
  // ====================================================

  static const double iconTiny = 16.0;
  static const double iconSmall = 20.0;
  static const double iconNormal = 24.0;
  static const double iconLarge = 32.0;
  static const double iconExtraLarge = 48.0;

  // ====================================================
  // COMPONENT SIZES
  // ====================================================

  static const double buttonHeight = 56.0;
  static const double buttonHeightSmall = 40.0;
  static const double inputHeight = 60.0;
  
  static const double appBarHeight = 64.0;
  static const double bottomNavBarHeight = 72.0;
  
  static const double cardHeightLarge = 200.0;
  static const double cardHeightNormal = 120.0;
  static const double cardWidthNormal = 160.0;

  static const double avatarSmall = 32.0;
  static const double avatarNormal = 48.0;
  static const double avatarLarge = 96.0;

  // ====================================================
  // RESPONSIVE BREAKPOINTS
  // ====================================================

  static const double mobileBreakPoint = 600.0;
  static const double tabletBreakPoint = 900.0;
  static const double desktopBreakPoint = 1200.0;

  // ====================================================
  // UTILITIES
  // ====================================================

  /// Returns true if the screen width is less than the mobile breakpoint.
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakPoint;

  /// Returns true if the screen width is between mobile and tablet breakpoints.
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakPoint &&
      MediaQuery.of(context).size.width < tabletBreakPoint;

  /// Returns true if the screen width is greater than or equal to the desktop breakpoint.
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopBreakPoint;

  /// Returns the device screen width.
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  /// Returns the device screen height.
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
}
