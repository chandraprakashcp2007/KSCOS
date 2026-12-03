import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central SharedPreferences service for persisting user onboarding and preferences
class AppPreferencesService {
  static const String _keyHasCompletedOnboarding = 'has_completed_onboarding';
  static const String _keyDataSaverEnabled = 'data_saver_enabled';
  static const String _keySelectedLanguage = 'selected_language';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyReducedMotion = 'reduced_motion';
  static const String _keyNotificationSound = 'notification_sound';
  static const String _keyTextScale = 'text_scale';

  final SharedPreferences? _prefs;

  AppPreferencesService([this._prefs]);

  bool get hasCompletedOnboarding =>
      _prefs?.getBool(_keyHasCompletedOnboarding) ?? false;

  Future<bool> setOnboardingCompleted(bool completed) async {
    if (_prefs == null) return true;
    return _prefs.setBool(_keyHasCompletedOnboarding, completed);
  }

  bool get isDataSaverEnabled => _prefs?.getBool(_keyDataSaverEnabled) ?? false;

  Future<bool> setDataSaverEnabled(bool enabled) async {
    if (_prefs == null) return true;
    return _prefs.setBool(_keyDataSaverEnabled, enabled);
  }

  String get selectedLanguage =>
      _prefs?.getString(_keySelectedLanguage) ?? 'en';

  Future<bool> setSelectedLanguage(String lang) async {
    if (_prefs == null) return true;
    return _prefs.setString(_keySelectedLanguage, lang);
  }

  ThemeMode get themeMode {
    final value = _prefs?.getString(_keyThemeMode);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.dark,
    );
  }

  Future<bool> setThemeMode(ThemeMode mode) async =>
      _prefs?.setString(_keyThemeMode, mode.name) ?? true;

  bool get reducedMotion => _prefs?.getBool(_keyReducedMotion) ?? false;
  Future<bool> setReducedMotion(bool value) async =>
      _prefs?.setBool(_keyReducedMotion, value) ?? true;

  bool get notificationSoundEnabled =>
      _prefs?.getBool(_keyNotificationSound) ?? true;
  Future<bool> setNotificationSoundEnabled(bool value) async =>
      _prefs?.setBool(_keyNotificationSound, value) ?? true;

  double get textScale => _prefs?.getDouble(_keyTextScale) ?? 1.0;
  Future<bool> setTextScale(double value) async =>
      _prefs?.setDouble(_keyTextScale, value.clamp(0.85, 1.4).toDouble()) ??
      true;

  bool notificationEnabled(String category) =>
      _prefs?.getBool('notification_$category') ?? true;
  Future<bool> setNotificationEnabled(String category, bool enabled) async =>
      _prefs?.setBool('notification_$category', enabled) ?? true;

  Future<void> clearAll() async {
    await _prefs?.clear();
  }
}

/// Global provider for SharedPreferences instance (nullable for test safety)
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// Global provider for AppPreferencesService
final appPreferencesServiceProvider = Provider<AppPreferencesService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppPreferencesService(prefs);
});

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(appPreferencesServiceProvider).themeMode;

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(appPreferencesServiceProvider).setThemeMode(mode);
  }
}

final textScaleProvider = NotifierProvider<TextScaleNotifier, double>(
  TextScaleNotifier.new,
);

class TextScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(appPreferencesServiceProvider).textScale;

  Future<void> setScale(double scale) async {
    state = scale.clamp(0.85, 1.4).toDouble();
    await ref.read(appPreferencesServiceProvider).setTextScale(state);
  }
}

final reduceMotionProvider = NotifierProvider<ReduceMotionNotifier, bool>(
  ReduceMotionNotifier.new,
);

class ReduceMotionNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(appPreferencesServiceProvider).reducedMotion;

  Future<void> setReduced(bool value) async {
    state = value;
    await ref.read(appPreferencesServiceProvider).setReducedMotion(value);
  }
}
