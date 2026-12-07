import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/models/workout_phase.dart';

class PhaseProgressRing extends StatelessWidget {
  final WorkoutPhaseType phase;
  final int remainingSeconds;
  final double progress;
  final bool isPaused;

  const PhaseProgressRing({
    super.key,
    required this.phase,
    required this.remainingSeconds,
    required this.progress,
    this.isPaused = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = phase.color;
    final theme = Theme.of(context);

    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 230,
            height: 230,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 14,
              backgroundColor: color.withOpacity(0.16),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(phase.icon, size: 34, color: color),
              const SizedBox(height: 6),
              Text(
                TimeFormatter.formatMMSS(remainingSeconds),
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (isPaused)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'متوقف مؤقتاً',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
