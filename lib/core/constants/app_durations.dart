/// AppDurations - Centralized duration registry for the KSCOS application.
/// 
/// This class defines standardized time intervals for animations, 
/// timeouts, and other time-based logic throughout the application.
final class AppDurations {
  AppDurations._();

  // ====================================================
  // ANIMATION DURATIONS
  // ====================================================
  
  static const Duration instant = Duration.zero;
  static const Duration veryFast = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);
  static const Duration extraSlow = Duration(milliseconds: 1200);

  // MARK: - Component Specific Durations

  static const Duration pageTransition = normal;
  static const Duration dialogTransition = normal;
  static const Duration snackbarDisplay = Duration(seconds: 4);
  static const Duration tooltipDisplay = Duration(seconds: 2);
  static const Duration splashDelay = Duration(seconds: 2);

  // ====================================================
  // NETWORK & TIMEOUTS
  // ====================================================

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration cacheExpiration = Duration(hours: 24);

  // ====================================================
  // UTILITIES
  // ====================================================

  /// Multiplies a duration by a factor (useful for debug slow-mo).
  static Duration multiply(Duration duration, double factor) {
    return Duration(milliseconds: (duration.inMilliseconds * factor).round());
  }
}

// ====================================================
// EXTENSIONS
// ====================================================

extension DurationExtensions on int {
  /// Converts an integer (milliseconds) to a Duration.
  Duration get ms => Duration(milliseconds: this);

  /// Converts an integer (seconds) to a Duration.
  Duration get s => Duration(seconds: this);
}
