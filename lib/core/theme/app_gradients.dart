import 'package:flutter/material.dart';
import 'package:kscos/core/constants/app_colors.dart';

/// AppGradients - A comprehensive and high-end gradient library for KSCOS.
/// 
/// This class provides a centralized collection of gradients for every 
/// component and theme state in the application, ensuring a premium 
/// visual depth and startup-quality aesthetics.
final class AppGradients {
  AppGradients._();

  // ====================================================
  // PRIMARY & BRAND GRADIENTS
  // ====================================================
  
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryVertical = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient secondary = LinearGradient(
    colors: [AppColors.secondary, AppColors.secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ====================================================
  // SEMANTIC GRADIENTS
  // ====================================================

  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient error = LinearGradient(
    colors: [Color(0xFFD32F2F), Color(0xFFEF5350)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient warning = LinearGradient(
    colors: [Color(0xFFFFA000), Color(0xFFFFC107)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient info = LinearGradient(
    colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ====================================================
  // FEATURE SPECIFIC GRADIENTS
  // ====================================================

  static const LinearGradient food = LinearGradient(
    colors: [Color(0xFFFF5722), Color(0xFFFF8A65)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient juice = LinearGradient(
    colors: [Color(0xFFE91E63), Color(0xFFF06292)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient stationery = LinearGradient(
    colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient giftShop = LinearGradient(
    colors: [Color(0xFF9C27B0), Color(0xFFBA68C8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient wallet = LinearGradient(
    colors: [Color(0xFF009688), Color(0xFF4DB6AC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premium = LinearGradient(
    colors: [Color(0xFF6200EE), Color(0xFF9C27B0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient ai = LinearGradient(
    colors: [Color(0xFF6200EE), Color(0xFF03DAC6), Color(0xFFFF4081)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ====================================================
  // SURFACE & GLASS GRADIENTS
  // ====================================================

  static const LinearGradient glass = LinearGradient(
    colors: [Color(0x1AFFFFFF), Color(0x0DFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceDark = LinearGradient(
    colors: [Color(0xFF1E1E1E), Color(0xFF121212)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient overlay = LinearGradient(
    colors: [Colors.transparent, Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ====================================================
  // COMPONENT GRADIENTS
  // ====================================================

  static const LinearGradient appBar = primary;
  static const LinearGradient fab = primaryVertical;
  static const LinearGradient button = primary;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  /// Returns a radial gradient for background highlighting.
  static RadialGradient glow(Color color) {
    return RadialGradient(
      colors: [color.withOpacity(0.3), Colors.transparent],
      center: Alignment.center,
      radius: 0.8,
    );
  }

  /// Returns a shimmer gradient for loading states.
  static LinearGradient shimmer() {
    return const LinearGradient(
      colors: [
        Color(0xFFEBEBF4),
        Color(0xFFF4F4F4),
        Color(0xFFEBEBF4),
      ],
      stops: [0.1, 0.3, 0.4],
      begin: Alignment(-1.0, -0.3),
      end: Alignment(1.0, 0.3),
    );
  }
}

// ====================================================
// EXTENSIONS
// ====================================================

extension GradientExtension on Gradient {
  /// Wraps the gradient into a BoxDecoration.
  BoxDecoration toDecoration({
    BorderRadius? borderRadius,
    BoxBorder? border,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      gradient: this,
      borderRadius: borderRadius,
      border: border,
      boxShadow: boxShadow,
    );
  }
}
