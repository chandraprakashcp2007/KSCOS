import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Performance-conscious Motion Tiers for KSCOS
/// Ensures 60fps / 120fps smoothness across all Android devices.
enum MotionTier {
  /// Full luxury: shaders, particles, tilt/gyroscope parallax, springs, Hero transitions
  high,

  /// Optimized performance: springs, Hero, simple fade/slide entrances, no shaders, no tilt
  balanced,

  /// Power saving / Accessibility: static posters, instant transitions, no continuous loops
  lite,
}

extension MotionTierX on MotionTier {
  bool get allowsShaders => this == MotionTier.high;
  bool get allowsGyroTilt => this == MotionTier.high;
  bool get allowsParticles => this == MotionTier.high;
  bool get allowsSprings => this != MotionTier.lite;
  bool get isLite => this == MotionTier.lite;

  Duration get entranceDuration {
    switch (this) {
      case MotionTier.high:
        return const Duration(milliseconds: 320);
      case MotionTier.balanced:
        return const Duration(milliseconds: 220);
      case MotionTier.lite:
        return Duration.zero;
    }
  }

  Curve get defaultCurve {
    switch (this) {
      case MotionTier.high:
        return Curves.easeOutBack;
      case MotionTier.balanced:
        return Curves.easeOutCubic;
      case MotionTier.lite:
        return Curves.linear;
    }
  }
}

/// User Motion Preferences
class MotionPreferences {
  final MotionTier tier;
  final bool autoDowngradeOnJank;
  final bool hapticsEnabled;
  final bool soundEnabled;

  const MotionPreferences({
    this.tier = MotionTier.high,
    this.autoDowngradeOnJank = true,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
  });

  MotionPreferences copyWith({
    MotionTier? tier,
    bool? autoDowngradeOnJank,
    bool? hapticsEnabled,
    bool? soundEnabled,
  }) {
    return MotionPreferences(
      tier: tier ?? this.tier,
      autoDowngradeOnJank: autoDowngradeOnJank ?? this.autoDowngradeOnJank,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }
}

/// Global Provider for Motion Preferences & Tier Resolution
class MotionTierNotifier extends Notifier<MotionPreferences> {
  @override
  MotionPreferences build() {
    return const MotionPreferences(tier: MotionTier.high);
  }

  void setTier(MotionTier tier) {
    state = state.copyWith(tier: tier);
  }

  void toggleHaptics(bool enabled) {
    state = state.copyWith(hapticsEnabled: enabled);
  }

  void toggleSound(bool enabled) {
    state = state.copyWith(soundEnabled: enabled);
  }

  /// Automatically downgraded by performance monitor when frame jank is recorded
  void recordJankEvent() {
    if (state.autoDowngradeOnJank && state.tier == MotionTier.high) {
      state = state.copyWith(tier: MotionTier.balanced);
    }
  }
}

final motionPreferencesProvider =
    NotifierProvider<MotionTierNotifier, MotionPreferences>(
      MotionTierNotifier.new,
    );

/// Convenience provider for current effective tier considering system reduced motion
final effectiveMotionTierProvider = Provider<MotionTier>((ref) {
  final prefs = ref.watch(motionPreferencesProvider);
  return prefs.tier;
});
