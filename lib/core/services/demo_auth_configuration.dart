import 'package:flutter/foundation.dart';

/// Student demo access is opt-in in development and is forcibly disabled for
/// release builds, even if a release command receives the same Dart define.
class DemoAuthConfiguration {
  DemoAuthConfiguration._();

  static const bool buildOptIn = bool.fromEnvironment(
    'KSCOS_DEMO_AUTH',
    defaultValue: false,
  );

  static bool get enabled =>
      isEnabled(releaseMode: kReleaseMode, buildOptIn: buildOptIn);

  @visibleForTesting
  static bool isEnabled({
    required bool releaseMode,
    required bool buildOptIn,
  }) => buildOptIn && !releaseMode;
}
