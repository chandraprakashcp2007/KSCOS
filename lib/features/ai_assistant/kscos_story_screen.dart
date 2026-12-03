import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/creator_portfolio_link.dart';
import 'assistant_voice_service.dart';
import 'kscos_story_content.dart';

class KscosStoryScreen extends ConsumerStatefulWidget {
  const KscosStoryScreen({super.key});

  @override
  ConsumerState<KscosStoryScreen> createState() => _KscosStoryScreenState();
}

class _KscosStoryScreenState extends ConsumerState<KscosStoryScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AssistantVoiceService _voice;
  int _sentence = 0;
  int _playbackEnd = 0;
  bool _playing = false;
  bool _paused = false;
  bool _muted = false;
  double _speechRate = 0.42;
  double _volume = 0.9;
  int _playbackEpoch = 0;
  String? _error;

  List<String> get _allSentences => [
    for (final section in KscosProjectStory.sections) ...section.narration,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _voice = ref.read(assistantVoiceServiceProvider);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.94,
      upperBound: 1.06,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_pause());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulse.dispose();
    unawaited(_voice.stopSpeaking());
    super.dispose();
  }

  Future<void> _play({int? from, int? through}) async {
    if (from != null) {
      _sentence = from;
      _playbackEnd = through ?? _allSentences.length;
    } else if (!_paused) {
      _playbackEnd = _allSentences.length;
    }
    if (_sentence >= _playbackEnd) _sentence = 0;
    final epoch = ++_playbackEpoch;
    final voice = _voice;
    voice.clearError();
    await voice.stopSpeaking();
    await voice.setSpeechRate(_speechRate);
    await voice.setVolume(_muted ? 0 : _volume);
    if (!mounted || epoch != _playbackEpoch) return;
    setState(() {
      _playing = true;
      _paused = false;
      _error = null;
    });
    _pulse.repeat(reverse: true);
    while (mounted &&
        _playing &&
        epoch == _playbackEpoch &&
        _sentence < _playbackEnd) {
      final index = _sentence;
      await voice.speak(_allSentences[index], AssistantLanguage.english);
      if (!mounted || !_playing || epoch != _playbackEpoch) return;
      if (voice.error != null) {
        setState(() {
          _playing = false;
          _error = voice.error;
        });
        _pulse.stop();
        return;
      }
      setState(() => _sentence = index + 1);
    }
    if (mounted && _sentence >= _playbackEnd) {
      setState(() {
        _playing = false;
        _paused = false;
      });
      _pulse.stop();
    }
  }

  Future<void> _pause() async {
    if (!_playing) return;
    _playbackEpoch++;
    setState(() {
      _playing = false;
      _paused = true;
    });
    _pulse.stop();
    await _voice.stopSpeaking();
  }

  Future<void> _stop() async {
    _playbackEpoch++;
    setState(() {
      _playing = false;
      _paused = false;
      _sentence = 0;
      _playbackEnd = _allSentences.length;
    });
    _pulse.stop();
    await _voice.stopSpeaking();
  }

  Future<void> _toggleMute() async {
    setState(() => _muted = !_muted);
    await ref
        .read(assistantVoiceServiceProvider)
        .setVolume(_muted ? 0 : _volume);
  }

  Future<void> _openLink(Uri uri) async {
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This link could not be opened.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This link could not be opened.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _sentence.clamp(0, _allSentences.length - 1);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        title: const Text('THE STORY OF KSCOS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _aboutCard(),
          const SizedBox(height: 12),
          _hero(current),
          const SizedBox(height: 16),
          _playback(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Voice output is unavailable. Read the transcript below.',
                style: const TextStyle(color: AppColors.nonVegRed),
              ),
            ),
          const SizedBox(height: 24),
          _heading('THE DOCUMENTED JOURNEY'),
          const SizedBox(height: 8),
          for (final point in KscosProjectStory.timeline) _timeline(point),
          const SizedBox(height: 22),
          _heading('FIVE CAMPUS SERVICES'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: KscosProjectStory.shops
                .map(
                  (name) => Chip(
                    label: Text(name),
                    avatar: const Icon(Icons.storefront_rounded, size: 17),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),
          _heading('CREATOR'),
          Card(
            color: AppColors.charcoalCard,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    KscosProjectStory.creator,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: AppColors.goldChampagne),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'B.E. student · Electronics and Computer Engineering · KIOT, Salem',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  const CreatorPortfolioLink(),
                  Wrap(
                    children: [
                      TextButton.icon(
                        onPressed: () =>
                            _openLink(Uri.parse(KscosProjectStory.githubUrl)),
                        icon: const Icon(Icons.code_rounded),
                        label: const Text('GITHUB'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _openLink(Uri.parse(KscosProjectStory.projectUrl)),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('PROJECT REPOSITORY'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          _heading('FULL STORY TRANSCRIPT'),
          for (
            var sectionIndex = 0;
            sectionIndex < KscosProjectStory.sections.length;
            sectionIndex++
          )
            _transcript(sectionIndex, KscosProjectStory.sections[sectionIndex]),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Voice uses the device speech engine. Recognition is available for English, Tamil, and Tanglish through English-India recognition when installed. Automatic translation and generative AI are not configured.',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutCard() => Card(
    color: AppColors.graphiteSurface,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('ABOUT KSCOS'),
          const SizedBox(height: 6),
          const Text(
            'KSCOS is a campus services application created by Chandra Prakash at KIOT, Salem. It brings five shop experiences into one Flutter app. The original project start date could not be verified, and live backend workflows still require external Supabase configuration.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose Listen to the Journey for the full, on-demand English narration.',
            style: TextStyle(color: AppColors.goldChampagne, fontSize: 12),
          ),
        ],
      ),
    ),
  );

  Widget _hero(int current) => Card(
    color: AppColors.charcoalCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => Transform.scale(
              scale: _playing ? _pulse.value : 1,
              child: child,
            ),
            child: Container(
              width: 94,
              height: 94,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.goldPrimary.withValues(alpha: 0.12),
                border: Border.all(color: AppColors.goldChampagne),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldPrimary.withValues(alpha: 0.28),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: const Icon(
                Icons.graphic_eq_rounded,
                size: 44,
                color: AppColors.goldChampagne,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'THE STORY OF KSCOS',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.goldChampagne,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'An idea. A journey. A campus innovation.',
            style: TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            _playing
                ? 'NOW NARRATING · ENGLISH'
                : _paused
                ? 'PAUSED · ${_sectionName(current)}'
                : 'PROFESSIONAL ENGLISH NARRATION',
            style: const TextStyle(
              color: AppColors.goldChampagne,
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _allSentences[current],
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textPrimary, height: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Resume begins again at the start of the current sentence.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ],
      ),
    ),
  );

  Widget _playback() => Card(
    color: AppColors.graphiteSurface,
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'LISTEN TO THE JOURNEY',
              style: TextStyle(
                color: AppColors.goldChampagne,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              IconButton.filledTonal(
                tooltip: _playing
                    ? 'Pause narration'
                    : _paused
                    ? 'Resume narration'
                    : 'Play full story',
                onPressed: _playing ? _pause : () => _play(),
                icon: Icon(
                  _playing
                      ? Icons.pause_rounded
                      : _paused
                      ? Icons.play_arrow_rounded
                      : Icons.headphones_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Stop narration',
                onPressed: _stop,
                icon: const Icon(Icons.stop_rounded),
              ),
              IconButton(
                tooltip: 'Replay from beginning',
                onPressed: () => _play(from: 0),
                icon: const Icon(Icons.replay_rounded),
              ),
              IconButton(
                tooltip: _muted ? 'Unmute narration' : 'Mute narration',
                onPressed: _toggleMute,
                icon: Icon(
                  _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Text('SPEED', style: TextStyle(fontSize: 10)),
              Expanded(
                child: Slider(
                  value: _speechRate,
                  min: 0.25,
                  max: 0.65,
                  divisions: 8,
                  onChanged: _playing
                      ? null
                      : (value) => setState(() => _speechRate = value),
                ),
              ),
              const Text('VOLUME', style: TextStyle(fontSize: 10)),
              Expanded(
                child: Slider(
                  value: _volume,
                  min: 0,
                  max: 1,
                  divisions: 10,
                  onChanged: _playing
                      ? null
                      : (value) => setState(() => _volume = value),
                ),
              ),
            ],
          ),
          const Text(
            'English narration uses the voice installed on this device. Playback is on demand.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ],
      ),
    ),
  );

  Widget _timeline((String, String, String) point) => Card(
    color: AppColors.charcoalCard,
    child: ListTile(
      leading: const Icon(Icons.circle, size: 12, color: AppColors.goldPrimary),
      title: Text(point.$2),
      subtitle: Text('${point.$1} · ${point.$3}'),
    ),
  );

  Widget _transcript(int sectionIndex, KscosStorySection section) {
    final firstSentence = KscosProjectStory.sections
        .take(sectionIndex)
        .fold<int>(0, (count, item) => count + item.narration.length);
    return ExpansionTile(
      title: Text(section.title),
      subtitle: Text(section.summary),
      trailing: IconButton(
        tooltip: 'Play section: ${section.title}',
        onPressed: _playing
            ? null
            : () => _play(
                from: firstSentence,
                through: firstSentence + section.narration.length,
              ),
        icon: const Icon(Icons.play_circle_outline_rounded),
      ),
      children: [
        for (var offset = 0; offset < section.narration.length; offset++)
          ListTile(
            title: Text(section.narration[offset]),
            trailing: IconButton(
              tooltip: 'Play narration from this sentence',
              onPressed: _playing
                  ? null
                  : () => _play(from: firstSentence + offset),
              icon: const Icon(Icons.play_circle_outline_rounded),
            ),
          ),
      ],
    );
  }

  Widget _heading(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.goldChampagne,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  String _sectionName(int sentence) {
    var remaining = sentence;
    for (final section in KscosProjectStory.sections) {
      if (remaining < section.narration.length) return section.title;
      remaining -= section.narration.length;
    }
    return 'Story complete';
  }
}
