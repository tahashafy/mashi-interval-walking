import 'package:flutter/material.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';

enum WorkoutPhaseType {
  idle,
  warmup,
  fastWalk,
  slowWalk,
  cooldown,
  completed,
}

extension WorkoutPhaseExtension on WorkoutPhaseType {
  String get arabicTitle {
    switch (this) {
      case WorkoutPhaseType.idle:
        return AppStrings.phaseIdle;
      case WorkoutPhaseType.warmup:
        return AppStrings.phaseWarmup;
      case WorkoutPhaseType.fastWalk:
        return AppStrings.phaseFastWalk;
      case WorkoutPhaseType.slowWalk:
        return AppStrings.phaseSlowWalk;
      case WorkoutPhaseType.cooldown:
        return AppStrings.phaseCooldown;
      case WorkoutPhaseType.completed:
        return AppStrings.phaseCompleted;
    }
  }

  String get arabicHint {
    switch (this) {
      case WorkoutPhaseType.idle:
        return 'اضغط ابدأ لبدء جلسة المشي المتقطع';
      case WorkoutPhaseType.warmup:
        return 'خطوة هادئة لتهيئة العضلات والمفاصل';
      case WorkoutPhaseType.fastWalk:
        return 'أسرع وتيرة مريحة — حرّك ذراعيك بنشاط';
      case WorkoutPhaseType.slowWalk:
        return 'خفف السرعة والتقط أنفاسك بانتظام';
      case WorkoutPhaseType.cooldown:
        return 'تدرج في التهدئة لإعادة النبض لوضعه الطبيعي';
      case WorkoutPhaseType.completed:
        return 'تم حفظ جلستك في سجل التمارين';
    }
  }

  Color get color {
    switch (this) {
      case WorkoutPhaseType.idle:
        return const Color(0xFF455A64);
      case WorkoutPhaseType.warmup:
        return AppTheme.warmupColor;
      case WorkoutPhaseType.fastWalk:
        return AppTheme.fastWalkAccent;
      case WorkoutPhaseType.slowWalk:
        return AppTheme.slowWalkColor;
      case WorkoutPhaseType.cooldown:
        return AppTheme.cooldownColor;
      case WorkoutPhaseType.completed:
        return AppTheme.completedColor;
    }
  }

  IconData get icon {
    switch (this) {
      case WorkoutPhaseType.idle:
        return Icons.directions_walk_rounded;
      case WorkoutPhaseType.warmup:
        return Icons.wb_sunny_outlined;
      case WorkoutPhaseType.fastWalk:
        return Icons.directions_run_rounded;
      case WorkoutPhaseType.slowWalk:
        return Icons.directions_walk_rounded;
      case WorkoutPhaseType.cooldown:
        return Icons.self_improvement_rounded;
      case WorkoutPhaseType.completed:
        return Icons.emoji_events_rounded;
    }
  }
}
