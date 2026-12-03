import 'package:flutter/services.dart';

/// Centralized Haptic Feedback Service for KSCOS
/// Provides precise tactile feedback across touchpoints with zero runtime overhead.
class HapticsService {
  HapticsService._();

  static bool isEnabled = true;

  /// Subtle click on tab/chip/category selection
  static Future<void> selectionClick() async {
    if (!isEnabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  /// Light tick on pressing buttons, stepper + / -
  static Future<void> lightImpact() async {
    if (!isEnabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  /// Medium pulse on adding item to cart or sliding switch
  static Future<void> mediumImpact() async {
    if (!isEnabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Heavy impact on critical actions
  static Future<void> heavyImpact() async {
    if (!isEnabled) return;
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  /// Rhythmic double pulse on successful order placement or QR verification
  static Future<void> successBurst() async {
    if (!isEnabled) return;
    try {
      await HapticFeedback.mediumImpact();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  /// Quick double vibration on error or validation rejection
  static Future<void> errorAlert() async {
    if (!isEnabled) return;
    try {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }
}
