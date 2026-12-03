import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

enum AssistantLanguage { english, tamil, tanglish }

extension AssistantLanguageLabels on AssistantLanguage {
  String get label => switch (this) {
    AssistantLanguage.english => 'English',
    AssistantLanguage.tamil => 'தமிழ்',
    AssistantLanguage.tanglish => 'Tanglish',
  };

  String get speechPrefix => this == AssistantLanguage.tamil ? 'ta' : 'en';
  String get speechLocale =>
      this == AssistantLanguage.tamil ? 'ta-IN' : 'en-IN';
  String get ttsLocale => this == AssistantLanguage.tamil ? 'ta-IN' : 'en-IN';
}

abstract interface class AssistantSpeechPlatform {
  Future<bool> initialize({
    required ValueChanged<String> onStatus,
    required ValueChanged<String> onError,
  });
  Future<bool> get hasPermission;
  Future<List<String>> locales();
  Future<void> listen({
    required String localeId,
    required void Function(String text, bool isFinal) onResult,
  });
  Future<void> stop();
  Future<void> cancel();
}

abstract interface class AssistantTtsPlatform {
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required ValueChanged<String> onError,
  });
  Future<void> setLanguage(String language);
  Future<void> setSpeechRate(double rate);
  Future<void> setVolume(double volume);
  Future<void> speak(String text);
  Future<void> stop();
}

class _SpeechToTextPlatform implements AssistantSpeechPlatform {
  final stt.SpeechToText _speech = stt.SpeechToText();

  @override
  Future<bool> initialize({
    required ValueChanged<String> onStatus,
    required ValueChanged<String> onError,
  }) => _speech.initialize(
    onStatus: onStatus,
    onError: (error) => onError(error.errorMsg),
  );

  @override
  Future<bool> get hasPermission => _speech.hasPermission;

  @override
  Future<List<String>> locales() async =>
      (await _speech.locales()).map((locale) => locale.localeId).toList();

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String, bool) onResult,
  }) => _speech.listen(
    onResult: (result) => onResult(result.recognizedWords, result.finalResult),
    listenOptions: stt.SpeechListenOptions(
      localeId: localeId,
      listenFor: const Duration(seconds: 20),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      cancelOnError: true,
      listenMode: stt.ListenMode.confirmation,
    ),
  );

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}

class _FlutterTtsPlatform implements AssistantTtsPlatform {
  final FlutterTts _tts = FlutterTts();

  @override
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required ValueChanged<String> onError,
  }) {
    _tts.setStartHandler(onStart);
    _tts.setCompletionHandler(onComplete);
    _tts.setCancelHandler(onCancel);
    _tts.setErrorHandler((error) => onError(error.toString()));
  }

  @override
  Future<void> setLanguage(String language) async {
    await _tts.setLanguage(language);
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _tts.setVolume(volume);
  }

  @override
  Future<void> speak(String text) async {
    await _tts.awaitSpeakCompletion(true);
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}

/// Short, user-started recognition plus explicit speech playback. No always-on mic.
class AssistantVoiceService extends ChangeNotifier {
  AssistantVoiceService({
    AssistantSpeechPlatform? speech,
    AssistantTtsPlatform? tts,
  }) : _speech = speech ?? _SpeechToTextPlatform(),
       _tts = tts ?? _FlutterTtsPlatform() {
    _tts.setHandlers(
      onStart: () => _setSpeaking(true),
      onComplete: () => _setSpeaking(false),
      onCancel: () => _setSpeaking(false),
      onError: (_) {
        _setSpeaking(false);
        _setError('Speech playback is unavailable on this device.');
      },
    );
  }

  final AssistantSpeechPlatform _speech;
  final AssistantTtsPlatform _tts;
  bool _initialized = false;
  bool _available = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isStarting = false;
  bool _disposed = false;
  int _recognitionEpoch = 0;
  String? _error;
  String _transcript = '';
  ValueChanged<bool>? _onListeningChanged;

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isAvailable => _available;
  String? get error => _error;
  String get transcript => _transcript;

  Future<bool> startListening({
    required AssistantLanguage language,
    required ValueChanged<String> onTranscript,
    required VoidCallback onFinalTranscript,
    required ValueChanged<bool> onListeningChanged,
  }) async {
    if (_isStarting) return false;
    if (_isListening) await cancelListening();
    final recognitionEpoch = ++_recognitionEpoch;
    _isStarting = true;
    _onListeningChanged = onListeningChanged;
    _setError(null);
    try {
      await stopSpeaking();
      if (!_initialized) {
        _available = await _speech.initialize(
          onError: _handleSpeechError,
          onStatus: _handleSpeechStatus,
        );
        _initialized = true;
      }
      if (recognitionEpoch != _recognitionEpoch || _disposed) return false;
      if (!_available || !await _speech.hasPermission) {
        _setError(
          'Microphone or speech permission is unavailable. Allow access in system settings or type your request.',
        );
        return false;
      }

      final locale = await _selectLocale(language);
      if (recognitionEpoch != _recognitionEpoch || _disposed) return false;
      if (locale == null) {
        _setError(
          '${language.label} speech recognition is not installed. Choose another language or type your request.',
        );
        return false;
      }

      _transcript = '';
      _isListening = true;
      _onListeningChanged?.call(true);
      notifyListeners();
      await _speech.listen(
        localeId: locale,
        onResult: (text, isFinal) {
          if (recognitionEpoch != _recognitionEpoch || _disposed) return;
          _transcript = text;
          onTranscript(text);
          if (isFinal) {
            _isListening = false;
            _onListeningChanged?.call(false);
            notifyListeners();
            onFinalTranscript();
          }
        },
      );
      if (recognitionEpoch != _recognitionEpoch || _disposed) {
        await _speech.cancel();
        _isListening = false;
        return false;
      }
      return true;
    } catch (_) {
      if (_disposed) return false;
      _isListening = false;
      _onListeningChanged?.call(false);
      _setError(
        'Voice input could not start. Check microphone permission or continue by typing.',
      );
      notifyListeners();
      return false;
    } finally {
      _isStarting = false;
    }
  }

  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {
      _setError('Voice input could not stop cleanly.');
    } finally {
      _isListening = false;
      _onListeningChanged?.call(false);
      notifyListeners();
    }
  }

  Future<void> cancelListening() async {
    _recognitionEpoch++;
    try {
      await _speech.cancel();
    } catch (_) {
      // Cancellation is best effort when the operating system already ended it.
    } finally {
      _isListening = false;
      _onListeningChanged?.call(false);
      notifyListeners();
    }
  }

  Future<String?> _selectLocale(AssistantLanguage language) async {
    final locales = await _speech.locales();
    final prefix = language.speechPrefix;
    final preferred = language.speechLocale.toLowerCase();
    for (final locale in locales) {
      if (locale.toLowerCase().replaceAll('_', '-') == preferred) return locale;
    }
    for (final locale in locales) {
      if (locale.toLowerCase().replaceAll('_', '-').startsWith('$prefix-')) {
        return locale;
      }
    }
    return null;
  }

  Future<void> setSpeechRate(double rate) async {
    if (!rate.isFinite) return;
    try {
      await _tts.setSpeechRate(rate.clamp(0.25, 0.65).toDouble());
    } catch (_) {
      _setError('Speech rate control is unavailable on this device.');
    }
  }

  Future<void> setVolume(double volume) async {
    if (!volume.isFinite) return;
    try {
      await _tts.setVolume(volume.clamp(0.0, 1.0).toDouble());
    } catch (_) {
      _setError('Voice volume control is unavailable on this device.');
    }
  }

  Future<void> speak(String text, AssistantLanguage language) async {
    final safeText = text.trim();
    if (safeText.isEmpty) return;
    try {
      await _speech.stop();
      _isListening = false;
      _onListeningChanged?.call(false);
      await _tts.setLanguage(language.ttsLocale);
      _isSpeaking = true;
      notifyListeners();
      await _tts.speak(safeText);
      _isSpeaking = false;
      notifyListeners();
    } catch (_) {
      _setSpeaking(false);
      _setError(
        '${language.label} voice output is unavailable. The text response is still available.',
      );
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {
      // TTS may not be initialized on the device yet.
    } finally {
      _setSpeaking(false);
    }
  }

  void clearError() => _setError(null);

  void _handleSpeechError(String error) {
    if (_disposed) return;
    _isListening = false;
    final message = error.toLowerCase().contains('permission')
        ? 'Microphone permission was denied. You can still type your request.'
        : 'Speech recognition stopped. Try again or type your request.';
    _setError(message);
    _onListeningChanged?.call(false);
    notifyListeners();
  }

  void _handleSpeechStatus(String status) {
    if (_disposed) return;
    _isListening = status == 'listening';
    _onListeningChanged?.call(_isListening);
    notifyListeners();
  }

  void _setSpeaking(bool value) {
    if (_disposed) return;
    _isSpeaking = value;
    notifyListeners();
  }

  void _setError(String? value) {
    if (_disposed) return;
    _error = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _recognitionEpoch++;
    _disposed = true;
    unawaited(_speech.cancel());
    unawaited(_tts.stop());
    super.dispose();
  }
}

final assistantVoiceServiceProvider = Provider<AssistantVoiceService>((ref) {
  final service = AssistantVoiceService();
  ref.onDispose(service.dispose);
  return service;
});
