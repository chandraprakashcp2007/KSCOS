import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// KSCOS - KIOT Smart Campus Ordering System
/// Central Theme Design System
/// 
/// This class provides a premium Material 3 design system for the KSCOS application.
/// It includes high-fidelity configurations for light and dark modes, typography,
/// component themes, and reusable design constants.
class KSCOSTheme {
  KSCOSTheme._();

  // ===========================================================================
  // DESIGN CONSTANTS
  // ===========================================================================

  /// Standard border radius constants used throughout the application.
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusXXL = 30.0;
  static const double radiusFull = 999.0;

  /// Standard spacing constants for layout consistency.
  static const double spaceXXS = 2.0;
  static const double spaceXS = 4.0;
  static const double spaceS = 8.0;
  static const double spaceM = 16.0;
  static const double spaceL = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;
  static const double space3XL = 64.0;

  /// Premium elevation/shadow definitions.
  static List<BoxShadow> softShadow(Brightness brightness) => [
        BoxShadow(
          color: brightness == Brightness.light
              ? const Color(0x0A000000)
              : const Color(0x33000000),
          blurRadius: 10,
          offset: const Offset(0, 4),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> mediumShadow(Brightness brightness) => [
        BoxShadow(
          color: brightness == Brightness.light
              ? const Color(0x0F000000)
              : const Color(0x4D000000),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: -2,
        ),
      ];

  static List<BoxShadow> strongShadow(Brightness brightness) => [
        BoxShadow(
          color: brightness == Brightness.light
              ? const Color(0x1A000000)
              : const Color(0x66000000),
          blurRadius: 30,
          offset: const Offset(0, 12),
          spreadRadius: -4,
        ),
      ];

  // ===========================================================================
  // COLOR PALETTES
  // ===========================================================================

  // Light Palette
  static const Color _lPrimary = Color(0xFF10B981); // Emerald 500
  static const Color _lOnPrimary = Colors.white;
  static const Color _lPrimaryContainer = Color(0xFFD1FAE5); // Emerald 100
  static const Color _lOnPrimaryContainer = Color(0xFF064E3B); // Emerald 900
  
  static const Color _lSecondary = Color(0xFF3B82F6); // Blue 500
  static const Color _lOnSecondary = Colors.white;
  static const Color _lSecondaryContainer = Color(0xFFDBEAFE);
  static const Color _lOnSecondaryContainer = Color(0xFF1E3A8A);

  static const Color _lTertiary = Color(0xFF8B5CF6); // Violet 500
  static const Color _lOnTertiary = Colors.white;
  static const Color _lTertiaryContainer = Color(0xFFEDE9FE);
  static const Color _lOnTertiaryContainer = Color(0xFF4C1D95);

  static const Color _lBackground = Color(0xFFF8FAFC); // Slate 50
  static const Color _lSurface = Colors.white;
  static const Color _lSurfaceVariant = Color(0xFFF1F5F9); // Slate 100
  static const Color _lOutline = Color(0xFFE2E8F0); // Slate 200
  static const Color _lOutlineVariant = Color(0xFFCBD5E1);

  static const Color _lError = Color(0xFFEF4444); // Red 500
  static const Color _lSuccess = Color(0xFF10B981);
  static const Color _lWarning = Color(0xFFF59E0B);
  static const Color _lInfo = Color(0xFF3B82F6);

  // Dark Palette
  static const Color _dPrimary = Color(0xFF10B981);
  static const Color _dOnPrimary = Colors.white;
  static const Color _dPrimaryContainer = Color(0xFF064E3B);
  static const Color _dOnPrimaryContainer = Color(0xFFD1FAE5);

  static const Color _dSecondary = Color(0xFF60A5FA);
  static const Color _dOnSecondary = Colors.black;
  static const Color _dSecondaryContainer = Color(0xFF1E3A8A);
  static const Color _dOnSecondaryContainer = Color(0xFFDBEAFE);

  static const Color _dBackground = Color(0xFF0A0A0A); // AMOLED Black
  static const Color _dSurface = Color(0xFF121212); // Deep Surface
  static const Color _dSurfaceVariant = Color(0xFF1E293B);
  static const Color _dOutline = Color(0xFF334155);

  static const Color _dError = Color(0xFFF87171);

  // ===========================================================================
  // THEME DEFINITIONS
  // ===========================================================================

  /// The entry point for the light theme configuration.
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  /// The entry point for the dark theme configuration.
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = _buildColorScheme(brightness);
    final textTheme = _buildTextTheme(brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      
      // Components
      appBarTheme: _buildAppBarTheme(colorScheme, textTheme),
      cardTheme: _buildCardTheme(colorScheme),
      buttonTheme: _buildButtonThemeData(colorScheme),
      elevatedButtonTheme: _buildElevatedButtonTheme(colorScheme, textTheme),
      filledButtonTheme: _buildFilledButtonTheme(colorScheme, textTheme),
      outlinedButtonTheme: _buildOutlinedButtonTheme(colorScheme, textTheme),
      textButtonTheme: _buildTextButtonTheme(colorScheme, textTheme),
      iconButtonTheme: _buildIconButtonTheme(colorScheme),
      floatingActionButtonTheme: _buildFABTheme(colorScheme),
      
      inputDecorationTheme: _buildInputDecorationTheme(colorScheme, textTheme),
      
      navigationBarTheme: _buildNavigationBarTheme(colorScheme, textTheme),
      navigationRailTheme: _buildNavigationRailTheme(colorScheme, textTheme),
      
      chipTheme: _buildChipTheme(colorScheme, textTheme),
      segmentedButtonTheme: _buildSegmentedButtonTheme(colorScheme, textTheme),
      
      tabBarTheme: _buildTabBarTheme(colorScheme, textTheme),
      bottomSheetTheme: _buildBottomSheetTheme(colorScheme),
      dialogTheme: _buildDialogTheme(colorScheme, textTheme),
      snackBarTheme: _buildSnackBarTheme(colorScheme, textTheme),
      
      listTileTheme: _buildListTileTheme(colorScheme, textTheme),
      dividerTheme: _buildDividerTheme(colorScheme),
      
      checkboxTheme: _buildCheckboxTheme(colorScheme),
      radioTheme: _buildRadioTheme(colorScheme),
      switchTheme: _buildSwitchTheme(colorScheme),
      sliderTheme: _buildSliderTheme(colorScheme),
      
      progressIndicatorTheme: _buildProgressIndicatorTheme(colorScheme),
      
      tooltipTheme: _buildTooltipTheme(colorScheme, textTheme),
      
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  // ===========================================================================
  // PRIVATE BUILDER METHODS
  // ===========================================================================

  static ColorScheme _buildColorScheme(Brightness brightness) {
    if (brightness == Brightness.light) {
      return const ColorScheme(
        brightness: Brightness.light,
        primary: _lPrimary,
        onPrimary: _lOnPrimary,
        primaryContainer: _lPrimaryContainer,
        onPrimaryContainer: _lOnPrimaryContainer,
        secondary: _lSecondary,
        onSecondary: _lOnSecondary,
        secondaryContainer: _lSecondaryContainer,
        onSecondaryContainer: _lOnSecondaryContainer,
        tertiary: _lTertiary,
        onTertiary: _lOnTertiary,
        tertiaryContainer: _lTertiaryContainer,
        onTertiaryContainer: _lOnTertiaryContainer,
        error: _lError,
        onError: Colors.white,
        surface: _lBackground,
        onSurface: Color(0xFF0F172A),
        surfaceContainerHighest: _lSurfaceVariant,
        onSurfaceVariant: Color(0xFF475569),
        outline: _lOutline,
        outlineVariant: _lOutlineVariant,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: Color(0xFF1E293B),
        onInverseSurface: Color(0xFFF8FAFC),
        inversePrimary: Color(0xFF6EE7B7),
      );
    } else {
      return const ColorScheme(
        brightness: Brightness.dark,
        primary: _dPrimary,
        onPrimary: _dOnPrimary,
        primaryContainer: _dPrimaryContainer,
        onPrimaryContainer: _dOnPrimaryContainer,
        secondary: _dSecondary,
        onSecondary: _dOnSecondary,
        secondaryContainer: _dSecondaryContainer,
        onSecondaryContainer: _dOnSecondaryContainer,
        tertiary: Color(0xFFA78BFA),
        onTertiary: Colors.black,
        tertiaryContainer: Color(0xFF4C1D95),
        onTertiaryContainer: Color(0xFFEDE9FE),
        error: _dError,
        onError: Colors.black,
        surface: _dBackground,
        onSurface: Color(0xFFF1F5F9),
        surfaceContainerHighest: _dSurfaceVariant,
        onSurfaceVariant: Color(0xFFCBD5E1),
        outline: _dOutline,
        outlineVariant: Color(0xFF475569),
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: Color(0xFFF8FAFC),
        onInverseSurface: Color(0xFF0F172A),
        inversePrimary: Color(0xFF059669),
      );
    }
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final color = brightness == Brightness.light 
        ? const Color(0xFF0F172A) 
        : const Color(0xFFF1F5F9);

    return GoogleFonts.poppinsTextTheme().copyWith(
      displayLarge: GoogleFonts.poppins(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: color,
        height: 1.12,
      ),
      displayMedium: GoogleFonts.poppins(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.16,
      ),
      displaySmall: GoogleFonts.poppins(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.22,
      ),
      headlineLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.25,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.29,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.33,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.27,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: color,
        height: 1.5,
      ),
      titleSmall: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
        height: 1.43,
      ),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        color: color,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: color,
        height: 1.43,
      ),
      bodySmall: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: color,
        height: 1.33,
      ),
      labelLarge: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: color,
        height: 1.43,
      ),
      labelMedium: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: color,
        height: 1.33,
      ),
      labelSmall: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: color,
        height: 1.45,
      ),
    );
  }

  static AppBarTheme _buildAppBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: colorScheme.brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
      iconTheme: IconThemeData(color: colorScheme.onSurface, size: 24),
      actionsIconTheme: IconThemeData(color: colorScheme.onSurface, size: 24),
    );
  }

  static CardThemeData _buildCardTheme(ColorScheme colorScheme) {
    return CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusXXL),
        side: BorderSide(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      color: colorScheme.brightness == Brightness.light ? _lSurface : _dSurface,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: spaceS, horizontal: spaceM),
      clipBehavior: Clip.antiAlias,
    );
  }

  static ButtonThemeData _buildButtonThemeData(ColorScheme colorScheme) {
    return ButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusL)),
      textTheme: ButtonTextTheme.primary,
      buttonColor: colorScheme.primary,
    );
  }

  static ElevatedButtonThemeData _buildElevatedButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: spaceL, vertical: spaceM),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ).copyWith(
        elevation: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return 2;
          if (states.contains(WidgetState.hovered)) return 1;
          return 0;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return Colors.white10;
          return null;
        }),
      ),
    );
  }

  static FilledButtonThemeData _buildFilledButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: spaceL, vertical: spaceM),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: spaceL, vertical: spaceM),
        side: BorderSide(color: colorScheme.outline, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
        foregroundColor: colorScheme.primary,
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: spaceM, vertical: spaceS),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusS),
        ),
        textStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static IconButtonThemeData _buildIconButtonTheme(ColorScheme colorScheme) {
    return IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        highlightColor: colorScheme.primary.withValues(alpha: 0.1),
        padding: const EdgeInsets.all(spaceS),
      ),
    );
  }

  static FloatingActionButtonThemeData _buildFABTheme(ColorScheme colorScheme) {
    return FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 4,
      focusElevation: 6,
      hoverElevation: 6,
      highlightElevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
      iconSize: 24,
    );
  }

  static InputDecorationTheme _buildInputDecorationTheme(ColorScheme colorScheme, TextTheme textTheme) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusL),
      borderSide: BorderSide(color: colorScheme.outline, width: 1.5),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusL),
      borderSide: BorderSide(color: colorScheme.primary, width: 2),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusL),
      borderSide: BorderSide(color: colorScheme.error, width: 1.5),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.brightness == Brightness.light
          ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      floatingLabelStyle: textTheme.titleSmall?.copyWith(
        color: colorScheme.primary,
        fontWeight: FontWeight.w700,
      ),
      prefixIconColor: colorScheme.onSurfaceVariant,
      suffixIconColor: colorScheme.onSurfaceVariant,
    );
  }

  static NavigationBarThemeData _buildNavigationBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return NavigationBarThemeData(
      backgroundColor: colorScheme.brightness == Brightness.light ? _lSurface : _dSurface,
      elevation: 0,
      height: 80,
      indicatorColor: colorScheme.primaryContainer.withValues(alpha: 0.5),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: colorScheme.primary, size: 26);
        }
        return IconThemeData(color: colorScheme.onSurfaceVariant, size: 24);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          );
        }
        return textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        );
      }),
    );
  }

  static NavigationRailThemeData _buildNavigationRailTheme(ColorScheme colorScheme, TextTheme textTheme) {
    final surfaceColor = colorScheme.brightness == Brightness.light ? _lSurface : _dSurface;
    return NavigationRailThemeData(
      backgroundColor: surfaceColor,
      elevation: 0,
      indicatorColor: colorScheme.primaryContainer,
      selectedIconTheme: IconThemeData(color: colorScheme.primary, size: 28),
      unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant, size: 24),
      selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: colorScheme.primary,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  static ChipThemeData _buildChipTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return ChipThemeData(
      backgroundColor: colorScheme.surfaceContainerHighest,
      disabledColor: colorScheme.outline.withValues(alpha: 0.5),
      selectedColor: colorScheme.primary,
      secondarySelectedColor: colorScheme.primary,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      labelStyle: textTheme.labelLarge,
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimary),
      brightness: colorScheme.brightness,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
      ),
      side: BorderSide.none,
      elevation: 0,
      pressElevation: 2,
    );
  }

  static SegmentedButtonThemeData _buildSegmentedButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: colorScheme.primary,
        selectedForegroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
        textStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  static TabBarThemeData _buildTabBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return TabBarThemeData(
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
      indicatorSize: TabBarIndicatorSize.label,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: colorScheme.primary, width: 3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }

  static BottomSheetThemeData _buildBottomSheetTheme(ColorScheme colorScheme) {
    final surfaceColor = colorScheme.brightness == Brightness.light ? _lSurface : _dSurface;
    return BottomSheetThemeData(
      backgroundColor: surfaceColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radiusXXL)),
      ),
      modalBackgroundColor: surfaceColor,
      clipBehavior: Clip.antiAlias,
    );
  }

  static DialogThemeData _buildDialogTheme(ColorScheme colorScheme, TextTheme textTheme) {
    final surfaceColor = colorScheme.brightness == Brightness.light ? _lSurface : _dSurface;
    return DialogThemeData(
      backgroundColor: surfaceColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusXL),
      ),
      titleTextStyle: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      contentTextStyle: textTheme.bodyMedium,
      actionsPadding: const EdgeInsets.all(spaceM),
    );
  }

  static SnackBarThemeData _buildSnackBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return SnackBarThemeData(
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colorScheme.onInverseSurface),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      insetPadding: const EdgeInsets.all(spaceM),
    );
  }

  static ListTileThemeData _buildListTileTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: spaceM, vertical: spaceXS),
      iconColor: colorScheme.onSurfaceVariant,
      textColor: colorScheme.onSurface,
      titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
      minLeadingWidth: 0,
      visualDensity: VisualDensity.comfortable,
    );
  }

  static DividerThemeData _buildDividerTheme(ColorScheme colorScheme) {
    return DividerThemeData(
      color: colorScheme.outline.withValues(alpha: 0.5),
      thickness: 1,
      space: 1,
      indent: spaceM,
      endIndent: spaceM,
    );
  }

  static CheckboxThemeData _buildCheckboxTheme(ColorScheme colorScheme) {
    return CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return null;
      }),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusXS),
      ),
      side: BorderSide(color: colorScheme.outline, width: 2),
    );
  }

  static RadioThemeData _buildRadioTheme(ColorScheme colorScheme) {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return colorScheme.outline;
      }),
    );
  }

  static SwitchThemeData _buildSwitchTheme(ColorScheme colorScheme) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.onPrimary;
        return colorScheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return colorScheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    );
  }

  static SliderThemeData _buildSliderTheme(ColorScheme colorScheme) {
    return SliderThemeData(
      activeTrackColor: colorScheme.primary,
      inactiveTrackColor: colorScheme.primaryContainer,
      thumbColor: colorScheme.primary,
      overlayColor: colorScheme.primary.withValues(alpha: 0.12),
      trackHeight: 6,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
    );
  }

  static ProgressIndicatorThemeData _buildProgressIndicatorTheme(ColorScheme colorScheme) {
    return ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.primaryContainer,
      refreshBackgroundColor: colorScheme.brightness == Brightness.light ? _lSurface : _dSurface,
      circularTrackColor: colorScheme.primaryContainer,
    );
  }

  static TooltipThemeData _buildTooltipTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(radiusS),
      ),
      textStyle: textTheme.labelSmall?.copyWith(color: colorScheme.onInverseSurface),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      waitDuration: const Duration(milliseconds: 500),
    );
  }
}
