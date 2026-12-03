import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/features/ai_assistant/assistant_voice_service.dart';
import 'package:kscos_canteen/features/ai_assistant/ai_assistant_screen.dart';
import 'package:kscos_canteen/features/ai_assistant/kscos_story_screen.dart';
import 'package:kscos_canteen/features/ai_assistant/kscos_story_content.dart';

void main() {
  testWidgets('backgrounding assistant cancels listening and speech', (
    tester,
  ) async {
    final speech = _FakeSpeech();
    final tts = _FakeTts();
    final service = AssistantVoiceService(speech: speech, tts: tts);
    addTearDown(service.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [assistantVoiceServiceProvider.overrideWithValue(service)],
        child: const MaterialApp(home: AiAssistantScreen()),
      ),
    );
    await tester.tap(find.byTooltip('Start voice input'));
    await tester.pump();
    expect(service.isListening, isTrue);

    final cancelsBeforeBackground = speech.cancelCount;
    final stopsBeforeBackground = tts.stopCount;
    final speaking = service.speak('Test response', AssistantLanguage.english);
    await tester.pump();
    expect(service.isSpeaking, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await speaking;

    expect(speech.cancelCount, greaterThan(cancelsBeforeBackground));
    expect(tts.stopCount, greaterThan(stopsBeforeBackground));
    expect(service.isListening, isFalse);
    expect(service.isSpeaking, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(service.isListening, isFalse);
    expect(service.isSpeaking, isFalse);
  });

  testWidgets('text input remains enabled when speech initialization fails', (
    tester,
  ) async {
    final service = AssistantVoiceService(
      speech: _FakeSpeech(available: false),
      tts: _FakeTts(),
    );
    addTearDown(service.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [assistantVoiceServiceProvider.overrideWithValue(service)],
        child: const MaterialApp(home: AiAssistantScreen()),
      ),
    );
    await tester.tap(find.byTooltip('Start voice input'));
    await tester.pump();
    final input = tester.widget<TextField>(find.byType(TextField));
    expect(input.enabled, isTrue);
    expect(find.textContaining('permission is unavailable'), findsOneWidget);
  });

  test('dispose invalidates pending recognition callbacks', () async {
    final speech = _FakeSpeech();
    final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
    var completed = false;
    await service.startListening(
      language: AssistantLanguage.english,
      onTranscript: (_) {},
      onFinalTranscript: () => completed = true,
      onListeningChanged: (_) {},
    );
    service.dispose();
    speech.emitSession(0, 'late result', true);
    expect(completed, isFalse);
    expect(speech.cancelCount, greaterThan(0));
  });

  test(
    'repeated start replaces the previous recognition session safely',
    () async {
      final speech = _FakeSpeech();
      final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
      addTearDown(service.dispose);
      var oldTranscript = '';
      var newTranscript = '';
      Future<bool> start(ValueChanged<String> onTranscript) =>
          service.startListening(
            language: AssistantLanguage.english,
            onTranscript: onTranscript,
            onFinalTranscript: () {},
            onListeningChanged: (_) {},
          );

      expect(await start((value) => oldTranscript = value), isTrue);
      expect(await start((value) => newTranscript = value), isTrue);
      expect(speech.listenCount, 2);
      expect(speech.maxActiveSessions, 1);
      speech.emitSession(0, 'stale transcript', true);
      expect(oldTranscript, isEmpty);
      speech.emitSession(1, 'current transcript', false);
      expect(newTranscript, 'current transcript');
    },
  );

  test(
    'concurrent start requests cannot create overlapping listeners',
    () async {
      final speech = _FakeSpeech()..initializationGate = Completer<bool>();
      final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
      addTearDown(service.dispose);
      Future<bool> start() => service.startListening(
        language: AssistantLanguage.english,
        onTranscript: (_) {},
        onFinalTranscript: () {},
        onListeningChanged: (_) {},
      );
      final first = start();
      expect(await start(), isFalse);
      speech.initializationGate!.complete(true);
      expect(await first, isTrue);
      expect(speech.listenCount, 1);
      expect(speech.maxActiveSessions, 1);
    },
  );

  test(
    'denied permission can be retried after settings grant access',
    () async {
      final speech = _FakeSpeech(permission: false);
      final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
      addTearDown(service.dispose);
      Future<bool> start() => service.startListening(
        language: AssistantLanguage.english,
        onTranscript: (_) {},
        onFinalTranscript: () {},
        onListeningChanged: (_) {},
      );
      expect(await start(), isFalse);
      speech.permission = true;
      expect(await start(), isTrue);
      expect(service.isListening, isTrue);
    },
  );

  test('speech service absence keeps text fallback available', () async {
    final service = AssistantVoiceService(
      speech: _FakeSpeech(available: false),
      tts: _FakeTts(),
    );
    addTearDown(service.dispose);
    expect(
      await service.startListening(
        language: AssistantLanguage.english,
        onTranscript: (_) {},
        onFinalTranscript: () {},
        onListeningChanged: (_) {},
      ),
      isFalse,
    );
    expect(service.error, contains('permission is unavailable'));
  });

  test('permission denial keeps text fallback available', () async {
    final speech = _FakeSpeech(permission: false);
    final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
    addTearDown(service.dispose);
    final started = await service.startListening(
      language: AssistantLanguage.english,
      onTranscript: (_) {},
      onFinalTranscript: () {},
      onListeningChanged: (_) {},
    );
    expect(started, isFalse);
    expect(service.isListening, isFalse);
    expect(service.error, contains('permission'));
  });

  test('recognizes Tamil locale and delivers final transcript', () async {
    final speech = _FakeSpeech(localeIds: ['en-IN', 'ta-IN']);
    final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
    addTearDown(service.dispose);
    final transcripts = <String>[];
    var completed = false;
    final started = await service.startListening(
      language: AssistantLanguage.tamil,
      onTranscript: transcripts.add,
      onFinalTranscript: () => completed = true,
      onListeningChanged: (_) {},
    );
    expect(started, isTrue);
    expect(speech.lastLocale, 'ta-IN');
    speech.emit('ஜெராக்ஸ்', true);
    expect(transcripts, ['ஜெராக்ஸ்']);
    expect(completed, isTrue);
    expect(service.isListening, isFalse);
  });

  test(
    'recognition permission errors are surfaced with a text fallback',
    () async {
      final speech = _FakeSpeech();
      final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
      addTearDown(service.dispose);
      await service.startListening(
        language: AssistantLanguage.english,
        onTranscript: (_) {},
        onFinalTranscript: () {},
        onListeningChanged: (_) {},
      );
      speech.fail('error_permission');
      expect(service.isListening, isFalse);
      expect(service.error, contains('permission was denied'));
    },
  );

  test(
    'Tanglish recognition prefers an installed Indian English locale',
    () async {
      final speech = _FakeSpeech(localeIds: ['en-US', 'en-IN', 'ta-IN']);
      final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
      addTearDown(service.dispose);
      await service.startListening(
        language: AssistantLanguage.tanglish,
        onTranscript: (_) {},
        onFinalTranscript: () {},
        onListeningChanged: (_) {},
      );
      expect(speech.lastLocale, 'en-IN');
    },
  );

  test('uninstalled Tamil speech reports a recoverable error', () async {
    final speech = _FakeSpeech(localeIds: ['en-US']);
    final service = AssistantVoiceService(speech: speech, tts: _FakeTts());
    addTearDown(service.dispose);
    expect(
      await service.startListening(
        language: AssistantLanguage.tamil,
        onTranscript: (_) {},
        onFinalTranscript: () {},
        onListeningChanged: (_) {},
      ),
      isFalse,
    );
    expect(service.error, contains('not installed'));
    expect(speech.lastLocale, isNull);
  });

  test(
    'speech output can be stopped and handles an unavailable TTS engine',
    () async {
      final output = _FakeTts();
      final service = AssistantVoiceService(speech: _FakeSpeech(), tts: output);
      addTearDown(service.dispose);
      await service.setSpeechRate(1.0);
      await service.setVolume(-1.0);
      expect(output.speechRate, 0.65);
      expect(output.volume, 0.0);
      final speaking = service.speak('Hello', AssistantLanguage.english);
      await Future<void>.delayed(Duration.zero);
      expect(service.isSpeaking, isTrue);
      output.completeSpeak();
      await speaking;
      expect(service.isSpeaking, isFalse);

      final interrupted = service.speak(
        'Another response',
        AssistantLanguage.english,
      );
      await Future<void>.delayed(Duration.zero);
      await service.stopSpeaking();
      await interrupted;
      expect(output.lastLanguage, 'en-IN');
      expect(output.spokenText, 'Another response');
      expect(service.isSpeaking, isFalse);

      output.failSpeak = true;
      await service.speak('வணக்கம்', AssistantLanguage.tamil);
      expect(service.error, contains('voice output is unavailable'));
    },
  );

  test(
    'story records dates honestly and answers developer and duration questions',
    () {
      expect(KscosProjectStory.creator, 'Chandra Prakash');
      expect(
        KscosProjectStory.answer('Who developed KSCOS'),
        contains('Chandra Prakash'),
      );
      expect(
        KscosProjectStory.answer('How long did development take'),
        contains('could not be verified'),
      );
      expect(
        KscosProjectStory.answer('Tell me about KSCOS'),
        contains('Main Food Court'),
      );
      expect(
        KscosProjectStory.answer('Show the developer portfolio'),
        contains('portfolio'),
      );
      expect(
        KscosProjectStory.portfolioUrl,
        'https://protfolio-eight-mauve.vercel.app/',
      );
      expect(
        KscosProjectStory.sections.map((section) => section.title),
        contains('A documented development journey'),
      );
    },
  );

  testWidgets(
    'story transcript exposes on-demand narration and playback controls',
    (tester) async {
      final tts = _FakeTts();
      final service = AssistantVoiceService(speech: _FakeSpeech(), tts: tts);
      addTearDown(service.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [assistantVoiceServiceProvider.overrideWithValue(service)],
          child: const MaterialApp(
            home: TickerMode(enabled: false, child: KscosStoryScreen()),
          ),
        ),
      );
      expect(find.text('THE STORY OF KSCOS'), findsNWidgets(2));
      expect(find.text('PROFESSIONAL ENGLISH NARRATION'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -520));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Play full story'), findsOneWidget);
      expect(find.byIcon(Icons.replay_rounded), findsOneWidget);
      await tester.tap(find.byTooltip('Play full story'));
      await tester.pump();
      await tester.pump();
      expect(tts.spokenText, 'Every meaningful project begins with an idea.');
      await tester.tap(find.byTooltip('Pause narration'));
      await tester.pump();
      await tester.pump();
      expect(find.byTooltip('Resume narration'), findsOneWidget);
      await tester.tap(find.byTooltip('Resume narration'));
      await tester.pump();
      await tester.pump();
      expect(tts.spokenText, 'Every meaningful project begins with an idea.');
      await tester.tap(find.byTooltip('Stop narration'));
      await tester.pump();
      expect(find.byTooltip('Play full story'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.replay_rounded));
      await tester.pump();
      await tester.pump();
      expect(tts.spokenText, 'Every meaningful project begins with an idea.');
    },
  );
}

class _FakeSpeech implements AssistantSpeechPlatform {
  _FakeSpeech({
    this.available = true,
    this.permission = true,
    this.localeIds = const ['en-IN', 'en-US', 'ta-IN'],
  });

  bool available;
  bool permission;
  List<String> localeIds;
  String? lastLocale;
  int cancelCount = 0;
  int listenCount = 0;
  int activeSessions = 0;
  int maxActiveSessions = 0;
  Completer<bool>? initializationGate;
  final List<void Function(String, bool)> _results = [];
  ValueChanged<String>? _onStatus;
  ValueChanged<String>? _onError;

  void emit(String text, bool isFinal) => _results.last(text, isFinal);
  void emitSession(int index, String text, bool isFinal) =>
      _results[index](text, isFinal);
  void fail(String message) => _onError?.call(message);

  @override
  Future<bool> initialize({
    required ValueChanged<String> onStatus,
    required ValueChanged<String> onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;
    return initializationGate?.future ?? available;
  }

  @override
  Future<bool> get hasPermission async => permission;

  @override
  Future<List<String>> locales() async => localeIds;

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String, bool) onResult,
  }) async {
    lastLocale = localeId;
    listenCount++;
    activeSessions++;
    if (activeSessions > maxActiveSessions) maxActiveSessions = activeSessions;
    _results.add(onResult);
    _onStatus?.call('listening');
  }

  @override
  Future<void> stop() async {
    activeSessions = 0;
    _onStatus?.call('notListening');
  }

  @override
  Future<void> cancel() async {
    cancelCount++;
    activeSessions = 0;
    _onStatus?.call('notListening');
  }
}

class _FakeTts implements AssistantTtsPlatform {
  late VoidCallback _onStart;
  late VoidCallback _onComplete;
  late VoidCallback _onCancel;
  late ValueChanged<String> _onError;
  String? lastLanguage;
  String? spokenText;
  double? speechRate;
  double? volume;
  bool failSpeak = false;
  int stopCount = 0;
  Completer<void>? _pendingSpeak;

  @override
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required ValueChanged<String> onError,
  }) {
    _onStart = onStart;
    _onComplete = onComplete;
    _onCancel = onCancel;
    _onError = onError;
  }

  @override
  Future<void> setLanguage(String language) async => lastLanguage = language;

  @override
  Future<void> setSpeechRate(double rate) async => speechRate = rate;

  @override
  Future<void> setVolume(double value) async => volume = value;

  @override
  Future<void> speak(String text) async {
    if (failSpeak) {
      _onError('No TTS engine');
      throw StateError('No TTS engine');
    }
    spokenText = text;
    _onStart();
    _pendingSpeak = Completer<void>();
    await _pendingSpeak!.future;
  }

  void completeSpeak() {
    _onComplete();
    if (_pendingSpeak != null && !_pendingSpeak!.isCompleted) {
      _pendingSpeak!.complete();
    }
  }

  @override
  Future<void> stop() async {
    stopCount++;
    _onCancel();
    if (_pendingSpeak != null && !_pendingSpeak!.isCompleted) {
      _pendingSpeak!.complete();
    }
  }
}
