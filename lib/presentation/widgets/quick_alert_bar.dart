import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/workout_provider.dart';

class QuickAlertBar extends StatelessWidget {
  const QuickAlertBar({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProv = context.watch<SettingsProvider>();
    final workoutProv = context.watch<WorkoutProvider>();
    final s = settingsProv.settings;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _ToggleChip(
          icon: Icons.record_voice_over_rounded,
          label: 'توجيه صوتي',
          active: s.voiceEnabled,
          onTap: () => settingsProv.toggleVoice(!s.voiceEnabled),
        ),
        _ToggleChip(
          icon: Icons.music_note_rounded,
          label: 'نغمات',
          active: s.soundEnabled,
          onTap: () => settingsProv.toggleSound(!s.soundEnabled),
        ),
        _ToggleChip(
          icon: Icons.vibration_rounded,
          label: 'اهتزاز',
          active: s.vibrationEnabled,
          onTap: () => settingsProv.toggleVibration(!s.vibrationEnabled),
        ),
        _ToggleChip(
          icon: Icons.light_mode_rounded,
          label: 'إبقاء الشاشة',
          active: s.keepScreenAwake,
          onTap: () => settingsProv.toggleKeepScreenAwake(
            !s.keepScreenAwake,
            isWorkoutActive: workoutProv.isActive,
          ),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return FilterChip(
      selected: active,
      onSelected: (_) => onTap(),
      avatar: Icon(
        icon,
        size: 18,
        color: active ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: active ? colorScheme.onPrimary : colorScheme.onSurface,
        ),
      ),
      selectedColor: colorScheme.primary,
      checkmarkColor: colorScheme.onPrimary,
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
