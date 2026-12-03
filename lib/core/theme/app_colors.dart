import 'package:material_ui/material_ui.dart';

/// Centralized Design System Colors for KSCOS (KIOT Campus Super App)
/// Signature "Black & Gold Luxe" Palette
///
/// Principles:
/// - Pure monochrome base: Deep Obsidian, Graphite, Charcoal, Ivory, White
/// - ONE signature accent: Champagne Gold metallic gradient
/// - Dietary tags: Veg Emerald and Non-Veg Crimson
class AppColors {
  AppColors._();

  // 1. Base Monochrome Surfaces (Dark Obsidian Canvas)
  static const Color obsidianCanvas = Color(0xFF07090D);
  static const Color graphiteSurface = Color(0xFF10141D);
  static const Color charcoalElevated = Color(0xFF181F2C);
  static const Color charcoalCard = Color(0xFF141923);
  static const Color surfaceBorder = Color(0xFF232B3B);
  static const Color surfaceHighlight = Color(0xFF2E384D);

  // 2. Signature Champagne Gold Accent System (Warm Metallic)
  static const Color goldPrimary = Color(0xFFD4AF37);
  static const Color goldChampagne = Color(0xFFF3E5AB);
  static const Color goldDark = Color(0xFFAA820A);
  static const Color goldAccent = Color(0xFFE5C158);
  static const Color goldGlow = Color(0x33D4AF37);
  static const Color goldSubtleTint = Color(0x1AD4AF37);

  // Signature Metallic Foil Gradient
  static const LinearGradient goldMetallicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFDF6E2),
      Color(0xFFF3E5AB),
      Color(0xFFD4AF37),
      Color(0xFFAA820A),
      Color(0xFFE5C158),
    ],
    stops: [0.0, 0.25, 0.55, 0.85, 1.0],
  );

  static const LinearGradient goldButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF5E7B2), Color(0xFFD4AF37), Color(0xFFB88E18)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient surfaceMachinedGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1C2433), Color(0xFF121620)],
  );

  // 3. Status & Dietary Accents
  static const Color vegGreen = Color(0xFF10B981);
  static const Color nonVegRed = Color(0xFFEF4444);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color infoBlue = Color(0xFF3B82F6);
  static const Color successGreen = Color(0xFF10B981);

  // 4. Monochrome Text & Glyphs
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textTertiary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF4B5563);

  // 5. Light Theme Palette (Ivory + Graphite + Gold)
  static const Color lightCanvas = Color(0xFFF6F6F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEFEFE9);
  static const Color lightBorder = Color(0xFFE0E0D8);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);

  // Aliases for backwards compatibility with earlier components
  static const Color brandBlack = obsidianCanvas;
  static const Color brandCharcoal = graphiteSurface;
  static const Color brandDarkGrey = charcoalElevated;
  static const Color brandMidGrey = surfaceBorder;
  static const Color brandLightGrey = textSecondary;
  static const Color brandSilver = Color(0xFFD1D5DB);
  static const Color brandOffWhite = textPrimary;
  static const Color brandPureWhite = Color(0xFFFFFFFF);
  static const Color background = obsidianCanvas;
  static const Color surface = graphiteSurface;
  static const Color surfaceElevated = charcoalElevated;
  static const Color saffronPrimary = goldPrimary;
  static const Color saffronDark = goldDark;
  static const Color saffronLight = goldChampagne;
  static const Color saffronSubtle = goldSubtleTint;
}
