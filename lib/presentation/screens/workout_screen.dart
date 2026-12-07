import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/models/workout_phase.dart';
import '../../domain/models/workout_profile.dart';
import '../providers/profiles_provider.dart';
import '../providers/workout_provider.dart';
import '../widgets/phase_progress_ring.dart';
import '../widgets/quick_alert_bar.dart';

class WorkoutScreen extends StatelessWidget {
  final VoidCallback onOpenProfiles;

  const WorkoutScreen({super.key, required this.onOpenProfiles});

  @override
  Widget build(BuildContext context) {
    final workout = context.watch<WorkoutProvider>();
    final profiles = context.watch<ProfilesProvider>();
    final selectedProfile = profiles.selectedProfile;

    if (profiles.isLoading || selectedProfile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final isIdle = workout.phase == WorkoutPhaseType.idle;
    final isCompleted = workout.phase == WorkoutPhaseType.completed;
    final phaseColor = workout.phase.color;

    final displayRemaining = isIdle
        ? selectedProfile.warmupSeconds
        : workout.phaseRemainingSeconds;
    final displayTotalRemaining = isIdle
        ? selectedProfile.totalDurationSeconds
        : workout.totalRemainingSeconds;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Active Profile Selector Card
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: workout.isActive ? null : onOpenProfiles,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: phaseColor.withOpacity(0.15),
                      child: Icon(Icons.tune_rounded, color: phaseColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedProfile.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'المدة الكلية: ${TimeFormatter.formatMinutesShort(selectedProfile.totalDurationSeconds)} • ${selectedProfile.cycles} دورات',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!workout.isActive)
                      const Icon(Icons.chevron_left_rounded),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // High-Contrast Phase Banner
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: phaseColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: phaseColor.withOpacity(0.32),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  workout.phase.arabicTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  workout.phase.arabicHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (workout.currentCycle > 0 && workout.totalCycles > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'الدورة ${workout.currentCycle} من ${workout.totalCycles}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Big Countdown Ring
          Center(
            child: PhaseProgressRing(
              phase: workout.phase,
              remainingSeconds: displayRemaining,
              progress: isIdle ? 0.0 : (isCompleted ? 1.0 : workout.phaseProgress),
              isPaused: workout.isPaused,
            ),
          ),

          const SizedBox(height: 14),

          // Total Remaining Time Chip
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'المتبقي الكلي: ${TimeFormatter.formatTotalDuration(displayTotalRemaining)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Live Pedometer / Distance / Calories Row
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.directions_walk_rounded,
                  label: 'الخطوات',
                  value: '${workout.steps}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  icon: Icons.route_rounded,
                  label: 'المسافة',
                  value: '${workout.distanceKm.toStringAsFixed(2)} كم',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'السعرات',
                  value: '${workout.caloriesBurned.round()} سُعرة',
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Quick Alert Toggles
          const QuickAlertBar(),

          const SizedBox(height: 22),

          // Main Action Buttons
          if (isIdle)
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () => workout.startWorkout(selectedProfile),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 32),
                label: const Text('ابدأ التمرين'),
              ),
            )
          else if (isCompleted)
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: workout.resetToIdle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 28),
                label: const Text('تمرين جديد'),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: workout.togglePause,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: workout.isPaused
                            ? Theme.of(context).colorScheme.primary
                            : Colors.amber.shade800,
                        foregroundColor: Colors.white,
                      ),
                      icon: Icon(
                        workout.isPaused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        size: 30,
                      ),
                      label: Text(workout.isPaused ? 'استئناف' : 'إيقاف مؤقت'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmStop(context, workout),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                        foregroundColor: Theme.of(context).colorScheme.onError,
                      ),
                      icon: const Icon(Icons.stop_rounded, size: 28),
                      label: const Text('إنهاء'),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _confirmStop(
    BuildContext context,
    WorkoutProvider workout,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنهاء التمرين؟'),
        content: const Text('هل تريد حفظ التقدم الحالي في السجل أم إلغاء الجلسة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancel'),
            child: const Text('متابعة التمرين'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: const Text('إنهاء بدون حفظ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'save'),
            child: const Text('حفظ وإنهاء'),
          ),
        ],
      ),
    );

    if (result == 'save') {
      await workout.stopWorkout(saveIfSubstantial: true);
    } else if (result == 'discard') {
      await workout.stopWorkout(saveIfSubstantial: false);
    }
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
