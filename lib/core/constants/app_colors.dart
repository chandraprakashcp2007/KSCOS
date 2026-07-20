import 'package:flutter/material.dart';

/// AppColors - The central color system for the KSCOS (KIOT Smart Campus Ordering System).
/// 
/// This class defines a comprehensive color palette including brand, semantic,
/// surface, and theme-specific colors. It supports Light, Dark, and AMOLED modes.
final class AppColors {
  AppColors._();

  // ====================================================
  // BRAND COLORS
  // ====================================================
  
  static const Color brandPrimary = Color(0xFF6200EE);
  static const Color brandSecondary = Color(0xFF03DAC6);
  static const Color brandAccent = Color(0xFFFF4081);
  
  // ====================================================
  // PRIMARY PALETTE
  // ====================================================
  
  static const Color primary = brandPrimary;
  static const Color primaryLight = Color(0xFFBB86FC);
  static const Color primaryDark = Color(0xFF3700B3);
  static const Color onPrimary = Colors.white;
  
  // ====================================================
  // SECONDARY PALETTE
  // ====================================================
  
  static const Color secondary = brandSecondary;
  static const Color secondaryLight = Color(0xFF66FFF9);
  static const Color secondaryDark = Color(0xFF00A896);
  static const Color onSecondary = Colors.black;

  // ====================================================
  // SEMANTIC COLORS
  // ====================================================

  static const Color success = Color(0xFF4CAF50);
  static const Color onSuccess = Colors.white;
  
  static const Color error = Color(0xFFE53935);
  static const Color onError = Colors.white;
  
  static const Color warning = Color(0xFFFFA000);
  static const Color onWarning = Colors.white;
  
  static const Color info = Color(0xFF2196F3);
  static const Color onInfo = Colors.white;

  // ====================================================
  // SURFACE & BACKGROUND
  // ====================================================

  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color backgroundAmoled = Colors.black;

  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E1E);
  
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF2C2C2C);

  // ====================================================
  // TEXT COLORS
  // ====================================================

  static const Color textPrimaryLight = Color(0xFF212121);
  static const Color textSecondaryLight = Color(0xFF757575);
  static const Color textDisabledLight = Color(0xFFBDBDBD);

  static const Color textPrimaryDark = Color(0xFFE1E1E1);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);
  static const Color textDisabledDark = Color(0xFF424242);

  // ====================================================
  // INTERFACE ELEMENTS
  // ====================================================

  static const Color borderLight = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFF383838);
  
  static const Color dividerLight = Color(0xFFEEEEEE);
  static const Color dividerDark = Color(0xFF262626);

  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowDark = Color(0x66000000);

  // ====================================================
  // FEATURE COLORS
  // ====================================================

  static const Color favorite = Color(0xFFFF2D55);
  static const Color rating = Color(0xFFFFCC00);
  static const Color cart = Color(0xFF6200EE);
  static const Color reward = Color(0xFFFF9500);
  
  static const Color admin = Color(0xFF607D8B);
  static const Color shopOwner = Color(0xFF795548);
  static const Color ai = Color(0xFF9C27B0);

  // ====================================================
  // GLASSMORPHISM & OVERLAYS
  // ====================================================

  static const Color glassBase = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color overlay = Color(0x80000000);

  // ====================================================
  // GRADIENTS
  // ====================================================

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF8E24AA), Color(0xFFD81B60)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  /// Gets the appropriate background color based on brightness and amoled flag.
  static Color getBackgroundColor(Brightness brightness, {bool amoled = false}) {
    if (brightness == Brightness.dark) {
      return amoled ? backgroundAmoled : backgroundDark;
    }
    return backgroundLight;
  }

  /// Gets the appropriate surface color based on brightness.
  static Color getSurfaceColor(Brightness brightness) {
    return brightness == Brightness.dark ? surfaceDark : surfaceLight;
  }

  /// Gets the primary text color based on brightness.
  static Color getPrimaryTextColor(Brightness brightness) {
    return brightness == Brightness.dark ? textPrimaryDark : textPrimaryLight;
  }
}

// ====================================================
// EXTENSIONS
// ====================================================

extension ColorExtensions on Color {
  /// Darkens a color by the specified percentage.
  Color darken([int percent = 10]) {
    assert(1 <= percent && percent <= 100);
    final f = 1 - percent / 100;
    return Color.fromARGB(
      alpha,
      (red * f).round(),
      (green * f).round(),
      (blue * f).round(),
    );
  }

  /// Lightens a color by the specified percentage.
  Color lighten([int percent = 10]) {
    assert(1 <= percent && percent <= 100);
    final f = percent / 100;
    return Color.fromARGB(
      alpha,
      (red + (255 - red) * f).round(),
      (green + (255 - green) * f).round(),
      (blue + (255 - blue) * f).round(),
    );
  }

  /// Converts the color to a MaterialColor swatch.
  MaterialColor toMaterialColor() {
    final List<double> strengths = <double>[.05];
    final Map<int, Color> swatch = <int, Color>{};
    final int r = red, g = green, b = blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (var strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(value, swatch);
  }
}
