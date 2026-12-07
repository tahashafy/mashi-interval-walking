import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class PedometerService {
  StreamSubscription<StepCount>? _subscription;
  int? _baselineSteps;
  int _sessionSteps = 0;
  bool _available = true;

  int get sessionSteps => _sessionSteps;
  bool get isAvailable => _available;

  Future<bool> requestPermissionAndStart(void Function(int steps) onStepUpdate) async {
    _baselineSteps = null;
    _sessionSteps = 0;

    final status = await Permission.activityRecognition.request();
    if (!status.isGranted && !status.isLimited) {
      _available = false;
      return false;
    }

    try {
      await _subscription?.cancel();
      _subscription = Pedometer.stepCountStream.listen(
        (StepCount event) {
          _baselineSteps ??= event.steps;
          final delta = event.steps - _baselineSteps!;
          _sessionSteps = delta < 0 ? 0 : delta;
          onStepUpdate(_sessionSteps);
        },
        onError: (_) {
          _available = false;
        },
        cancelOnError: false,
      );
      _available = true;
      return true;
    } catch (_) {
      _available = false;
      return false;
    }
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Distance in kilometers based on user stride length (cm)
  static double estimateDistanceKm(int steps, double strideCm) {
    return (steps * strideCm) / 100000.0;
  }

  /// Calories burned combining MET-based walking expenditure and fast-walk intensity
  static double estimateCalories({
    required double weightKg,
    required int fastSeconds,
    required int slowSeconds,
    required int steps,
  }) {
    // Fast walk ~4.5 METs, Slow walk ~3.0 METs
    final fastHours = fastSeconds / 3600.0;
    final slowHours = slowSeconds / 3600.0;
    final metCalories =
        (4.5 * weightKg * fastHours) + (3.0 * weightKg * slowHours);

    // If steps are available, blend slightly with step-based expenditure (~0.04 kcal/step * weight factor)
    if (steps > 0) {
      final stepCalories = steps * 0.04 * (weightKg / 70.0);
      return (metCalories * 0.5) + (stepCalories * 0.5);
    }
    return metCalories;
  }
}
