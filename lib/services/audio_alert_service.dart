import 'package:audio_session/audio_session.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';
import '../core/constants/app_strings.dart';
import '../domain/models/workout_phase.dart';

class AudioAlertService {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  AudioSession? _session;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    _session = await AudioSession.instance;
    await _session!.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.duckOthers,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.assistanceNavigationGuidance,
        ),
        androidAudioFocusGainType:
            AndroidAudioFocusGainType.gainTransientMayDuck,
        androidWillPauseWhenDucked: false,
      ),
    );

    // Configure audioplayers to not steal permanent focus
    await _player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceNavigationGuidance,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
      ),
    );

    // Configure Arabic TTS
    final languages = await _tts.getLanguages;
    if (languages is List) {
      if (languages.contains('ar-SA')) {
        await _tts.setLanguage('ar-SA');
      } else if (languages.contains('ar-EG')) {
        await _tts.setLanguage('ar-EG');
      } else {
        await _tts.setLanguage('ar');
      }
    } else {
      await _tts.setLanguage('ar');
    }

    await _tts.setSpeechRate(0.50);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.awaitSpeakCompletion(true);

    _initialized = true;
  }

  Future<void> playCountdownBeep({required bool soundEnabled}) async {
    if (!soundEnabled) return;
    await init();
    try {
      await _session?.setActive(true);
      await _player.stop();
      await _player.play(AssetSource('audio/countdown_beep.wav'));
      await Future.delayed(const Duration(milliseconds: 180));
      await _session?.setActive(false);
    } catch (_) {}
  }

  Future<void> triggerPhaseAlert({
    required WorkoutPhaseType phase,
    required int durationSeconds,
    required int currentCycle,
    required int totalCycles,
    required bool voiceEnabled,
    required bool soundEnabled,
    required bool vibrationEnabled,
  }) async {
    await init();

    // 1. Vibration (independent & immediate)
    if (vibrationEnabled) {
      _vibrateForPhase(phase);
    }

    // 2. Request transient audio ducking if sound or voice is enabled
    if (soundEnabled || voiceEnabled) {
      try {
        await _session?.setActive(true);
      } catch (_) {}
    }

    // 3. Sound chime
    if (soundEnabled) {
      final asset = switch (phase) {
        WorkoutPhaseType.fastWalk => 'audio/fast_walk.wav',
        WorkoutPhaseType.completed => 'audio/workout_complete.wav',
        _ => 'audio/slow_walk.wav',
      };
      try {
        await _player.stop();
        await _player.play(AssetSource(asset));
        await Future.delayed(const Duration(milliseconds: 520));
      } catch (_) {}
    }

    // 4. Arabic Voice Prompt (TTS)
    if (voiceEnabled) {
      final durationText = AppStrings.formatDurationArabic(durationSeconds);
      final phrase = switch (phase) {
        WorkoutPhaseType.warmup => AppStrings.ttsWarmup(durationText),
        WorkoutPhaseType.fastWalk =>
          AppStrings.ttsFastWalk(durationText, currentCycle, totalCycles),
        WorkoutPhaseType.slowWalk => AppStrings.ttsSlowWalk(durationText),
        WorkoutPhaseType.cooldown => AppStrings.ttsCooldown(durationText),
        WorkoutPhaseType.completed => AppStrings.ttsCompleted,
        WorkoutPhaseType.idle => '',
      };

      if (phrase.isNotEmpty) {
        try {
          await _tts.stop();
          await _tts.speak(phrase);
        } catch (_) {}
      }
    }

    // 5. Release audio focus so background music/podcasts return to full volume
    if (soundEnabled || voiceEnabled) {
      try {
        await _session?.setActive(false);
      } catch (_) {}
    }
  }

  Future<void> _vibrateForPhase(WorkoutPhaseType phase) async {
    try {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (!hasVibrator) return;

      final hasAmp = await Vibration.hasAmplitudeControl() ?? false;

      switch (phase) {
        case WorkoutPhaseType.fastWalk:
          // Double strong vibration for Fast Walk
          if (hasAmp) {
            await Vibration.vibrate(
              pattern: [0, 320, 120, 320],
              intensities: [0, 255, 0, 255],
            );
          } else {
            await Vibration.vibrate(pattern: [0, 320, 120, 320]);
          }
          break;
        case WorkoutPhaseType.completed:
          // Triple celebratory vibration
          await Vibration.vibrate(pattern: [0, 160, 90, 160, 90, 400]);
          break;
        case WorkoutPhaseType.warmup:
        case WorkoutPhaseType.slowWalk:
        case WorkoutPhaseType.cooldown:
          // Single gentle vibration for Slow Walk
          if (hasAmp) {
            await Vibration.vibrate(duration: 220, amplitude: 140);
          } else {
            await Vibration.vibrate(duration: 220);
          }
          break;
        case WorkoutPhaseType.idle:
          break;
      }
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _tts.stop();
    await _player.dispose();
  }
}
