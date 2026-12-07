import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/models/workout_phase.dart';
import '../../domain/models/workout_profile.dart';
import '../../domain/models/workout_session.dart';
import '../../services/audio_alert_service.dart';
import '../../services/foreground_timer_service.dart';
import '../../services/pedometer_service.dart';
import 'history_provider.dart';
import 'settings_provider.dart';

class WorkoutProvider extends ChangeNotifier {
  final AudioAlertService _audio = AudioAlertService();
  final PedometerService _pedometer = PedometerService();

  SettingsProvider? _settingsProvider;
  HistoryProvider? _historyProvider;
  WorkoutProfile? _activeProfile;

  WorkoutPhaseType _phase = WorkoutPhaseType.idle;
  int _phaseRemainingSeconds = 0;
  int _phaseTotalSeconds = 0;
  int _totalRemainingSeconds = 0;
  int _currentCycle = 0;
  bool _isRunning = false;
  bool _isPaused = false;

  int _elapsedTotalSeconds = 0;
  int _elapsedFastSeconds = 0;
  int _elapsedSlowSeconds = 0;
  int _steps = 0;

  bool _callbackRegistered = false;
  DateTime? _lastTickAt;

  // Getters
  WorkoutPhaseType get phase => _phase;
  int get phaseRemainingSeconds => _phaseRemainingSeconds;
  int get phaseTotalSeconds => _phaseTotalSeconds;
  int get totalRemainingSeconds => _totalRemainingSeconds;
  int get currentCycle => _currentCycle;
  int get totalCycles => _activeProfile?.cycles ?? 0;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  bool get isActive =>
      _phase != WorkoutPhaseType.idle && _phase != WorkoutPhaseType.completed;
  int get steps => _steps;
  bool get pedometerAvailable => _pedometer.isAvailable;

  double get phaseProgress {
    if (_phaseTotalSeconds <= 0) return 0.0;
    return 1.0 - (_phaseRemainingSeconds / _phaseTotalSeconds);
  }

  double get distanceKm {
    final stride = _settingsProvider?.settings.strideCm ?? 75.0;
    return PedometerService.estimateDistanceKm(_steps, stride);
  }

  double get caloriesBurned {
    final weight = _settingsProvider?.settings.weightKg ?? 75.0;
    return PedometerService.estimateCalories(
      weightKg: weight,
      fastSeconds: _elapsedFastSeconds,
      slowSeconds: _elapsedSlowSeconds,
      steps: _steps,
    );
  }

  void bindProviders(
    SettingsProvider settingsProvider,
    HistoryProvider historyProvider,
  ) {
    _settingsProvider = settingsProvider;
    _historyProvider = historyProvider;
  }

  Future<void> startWorkout(WorkoutProfile profile) async {
    _activeProfile = profile;
    _elapsedTotalSeconds = 0;
    _elapsedFastSeconds = 0;
    _elapsedSlowSeconds = 0;
    _steps = 0;
    _totalRemainingSeconds = profile.totalDurationSeconds;
    _isRunning = true;
    _isPaused = false;

    await _audio.init();

    // Keep screen awake if user enabled it
    if (_settingsProvider?.settings.keepScreenAwake ?? false) {
      await WakelockPlus.enable();
    }

    // Start pedometer
    await _pedometer.requestPermissionAndStart((newSteps) {
      _steps = newSteps;
      notifyListeners();
    });

    // Determine initial phase
    if (profile.warmupSeconds > 0) {
      _enterPhase(WorkoutPhaseType.warmup, profile.warmupSeconds, cycle: 0);
    } else if (profile.cycles > 0) {
      _enterPhase(WorkoutPhaseType.fastWalk, profile.fastSeconds, cycle: 1);
    } else if (profile.cooldownSeconds > 0) {
      _enterPhase(WorkoutPhaseType.cooldown, profile.cooldownSeconds, cycle: 0);
    }

    _registerForegroundCallback();
    _lastTickAt = DateTime.now();

    await ForegroundTimerService.start(
      title: '${_phase.arabicTitle} • ${TimeFormatter.formatMMSS(_phaseRemainingSeconds)}',
      body: _notificationSubtitle(),
    );

    notifyListeners();
  }

  void _registerForegroundCallback() {
    if (_callbackRegistered) return;
    FlutterForegroundTask.addTaskDataCallback(_onForegroundData);
    _callbackRegistered = true;
  }

  void _onForegroundData(Object data) {
    if (data is Map && data.containsKey('tick')) {
      _onTick();
    }
  }

  void _onTick() {
    if (!_isRunning || _isPaused || !isActive) return;

    final now = DateTime.now();
    // Calculate actual elapsed seconds to stay accurate even under CPU sleep
    int delta = 1;
    if (_lastTickAt != null) {
      final diff = now.difference(_lastTickAt!).inSeconds;
      if (diff >= 1 && diff <= 5) {
        delta = diff;
      } else if (diff == 0) {
        return;
      }
    }
    _lastTickAt = now;

    for (int i = 0; i < delta; i++) {
      if (!isActive) break;
      _stepOneSecond();
    }

    ForegroundTimerService.updateNotification(
      title: '${_phase.arabicTitle} • ${TimeFormatter.formatMMSS(_phaseRemainingSeconds)}',
      body: _notificationSubtitle(),
    );

    notifyListeners();
  }

  void _stepOneSecond() {
    _elapsedTotalSeconds++;
    if (_phase == WorkoutPhaseType.fastWalk) {
      _elapsedFastSeconds++;
    } else {
      _elapsedSlowSeconds++;
    }

    if (_phaseRemainingSeconds > 0) {
      _phaseRemainingSeconds--;
    }
    if (_totalRemainingSeconds > 0) {
      _totalRemainingSeconds--;
    }

    // 3-second countdown beep before phase switch
    if (_phaseRemainingSeconds == 3 ||
        _phaseRemainingSeconds == 2 ||
        _phaseRemainingSeconds == 1) {
      _audio.playCountdownBeep(
        soundEnabled: _settingsProvider?.settings.soundEnabled ?? true,
      );
    }

    if (_phaseRemainingSeconds <= 0) {
      _advanceToNextPhase();
    }
  }

  void _advanceToNextPhase() {
    final profile = _activeProfile;
    if (profile == null) return;

    switch (_phase) {
      case WorkoutPhaseType.warmup:
        if (profile.cycles > 0) {
          _enterPhase(WorkoutPhaseType.fastWalk, profile.fastSeconds, cycle: 1);
        } else if (profile.cooldownSeconds > 0) {
          _enterPhase(WorkoutPhaseType.cooldown, profile.cooldownSeconds, cycle: 0);
        } else {
          _finishWorkout();
        }
        break;

      case WorkoutPhaseType.fastWalk:
        if (profile.slowSeconds > 0) {
          _enterPhase(
            WorkoutPhaseType.slowWalk,
            profile.slowSeconds,
            cycle: _currentCycle,
          );
        } else if (_currentCycle < profile.cycles) {
          _enterPhase(
            WorkoutPhaseType.fastWalk,
            profile.fastSeconds,
            cycle: _currentCycle + 1,
          );
        } else if (profile.cooldownSeconds > 0) {
          _enterPhase(WorkoutPhaseType.cooldown, profile.cooldownSeconds, cycle: 0);
        } else {
          _finishWorkout();
        }
        break;

      case WorkoutPhaseType.slowWalk:
        if (_currentCycle < profile.cycles) {
          _enterPhase(
            WorkoutPhaseType.fastWalk,
            profile.fastSeconds,
            cycle: _currentCycle + 1,
          );
        } else if (profile.cooldownSeconds > 0) {
          _enterPhase(WorkoutPhaseType.cooldown, profile.cooldownSeconds, cycle: 0);
        } else {
          _finishWorkout();
        }
        break;

      case WorkoutPhaseType.cooldown:
        _finishWorkout();
        break;

      case WorkoutPhaseType.idle:
      case WorkoutPhaseType.completed:
        break;
    }
  }

  void _enterPhase(
    WorkoutPhaseType nextPhase,
    int durationSeconds, {
    required int cycle,
  }) {
    _phase = nextPhase;
    _phaseTotalSeconds = durationSeconds;
    _phaseRemainingSeconds = durationSeconds;
    _currentCycle = cycle;

    final s = _settingsProvider?.settings;
    _audio.triggerPhaseAlert(
      phase: nextPhase,
      durationSeconds: durationSeconds,
      currentCycle: cycle,
      totalCycles: _activeProfile?.cycles ?? 0,
      voiceEnabled: s?.voiceEnabled ?? true,
      soundEnabled: s?.soundEnabled ?? true,
      vibrationEnabled: s?.vibrationEnabled ?? true,
    );
  }

  Future<void> _finishWorkout() async {
    _phase = WorkoutPhaseType.completed;
    _phaseRemainingSeconds = 0;
    _totalRemainingSeconds = 0;
    _isRunning = false;
    _isPaused = false;

    _pedometer.stop();
    await WakelockPlus.disable();
    await ForegroundTimerService.stop();

    final s = _settingsProvider?.settings;
    await _audio.triggerPhaseAlert(
      phase: WorkoutPhaseType.completed,
      durationSeconds: 0,
      currentCycle: _currentCycle,
      totalCycles: totalCycles,
      voiceEnabled: s?.voiceEnabled ?? true,
      soundEnabled: s?.soundEnabled ?? true,
      vibrationEnabled: s?.vibrationEnabled ?? true,
    );

    if (_activeProfile != null && _elapsedTotalSeconds > 0) {
      await _historyProvider?.addSession(
        WorkoutSession(
          profileName: _activeProfile!.name,
          completedAt: DateTime.now(),
          totalSeconds: _elapsedTotalSeconds,
          fastWalkSeconds: _elapsedFastSeconds,
          steps: _steps,
          distanceKm: distanceKm,
          caloriesBurned: caloriesBurned,
        ),
      );
    }

    notifyListeners();
  }

  void togglePause() {
    if (!isActive) return;
    _isPaused = !_isPaused;
    _lastTickAt = DateTime.now();
    ForegroundTimerService.updateNotification(
      title: _isPaused
          ? 'متوقف مؤقتاً • ${TimeFormatter.formatMMSS(_phaseRemainingSeconds)}'
          : '${_phase.arabicTitle} • ${TimeFormatter.formatMMSS(_phaseRemainingSeconds)}',
      body: _notificationSubtitle(),
    );
    notifyListeners();
  }

  Future<void> stopWorkout({bool saveIfSubstantial = false}) async {
    final shouldSave = saveIfSubstantial && _elapsedTotalSeconds >= 60;
    if (shouldSave && _activeProfile != null) {
      await _historyProvider?.addSession(
        WorkoutSession(
          profileName: '${_activeProfile!.name} (مختصر)',
          completedAt: DateTime.now(),
          totalSeconds: _elapsedTotalSeconds,
          fastWalkSeconds: _elapsedFastSeconds,
          steps: _steps,
          distanceKm: distanceKm,
          caloriesBurned: caloriesBurned,
        ),
      );
    }

    _phase = WorkoutPhaseType.idle;
    _phaseRemainingSeconds = 0;
    _phaseTotalSeconds = 0;
    _totalRemainingSeconds = 0;
    _currentCycle = 0;
    _isRunning = false;
    _isPaused = false;
    _pedometer.stop();
    await WakelockPlus.disable();
    await ForegroundTimerService.stop();
    notifyListeners();
  }

  void resetToIdle() {
    _phase = WorkoutPhaseType.idle;
    _phaseRemainingSeconds = 0;
    _phaseTotalSeconds = 0;
    _totalRemainingSeconds = 0;
    _currentCycle = 0;
    _steps = 0;
    _elapsedTotalSeconds = 0;
    _elapsedFastSeconds = 0;
    _elapsedSlowSeconds = 0;
    notifyListeners();
  }

  String _notificationSubtitle() {
    final rem = TimeFormatter.formatTotalDuration(_totalRemainingSeconds);
    if (_currentCycle > 0) {
      return 'الدورة $_currentCycle من $totalCycles • المتبقي $rem';
    }
    return 'الوقت المتبقي $rem';
  }

  @override
  void dispose() {
    if (_callbackRegistered) {
      FlutterForegroundTask.removeTaskDataCallback(_onForegroundData);
    }
    _pedometer.stop();
    _audio.dispose();
    super.dispose();
  }
}
