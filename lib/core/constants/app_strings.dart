import 'package:flutter/material.dart';

class AppStrings {
  static const String appTitle = 'المشي المتقطع';
  static const String tabWorkout = 'التمرين';
  static const String tabProfiles = 'البرامج';
  static const String tabHistory = 'السجل';
  static const String tabSettings = 'الإعدادات';

  // Phase names
  static const String phaseIdle = 'جاهز للبدء';
  static const String phaseWarmup = 'الإحماء';
  static const String phaseFastWalk = 'مشي سريع جداً';
  static const String phaseSlowWalk = 'مشي بطيء (راحة)';
  static const String phaseCooldown = 'التهدئة';
  static const String phaseCompleted = 'انتهى التمرين';

  // TTS Announcements
  static String ttsWarmup(String durationText) =>
      'ابدأ الإحماء بالمشي البطيء لمدة $durationText';

  static String ttsFastWalk(String durationText, int cycle, int totalCycles) =>
      'ابدأ المشي السريع الآن لمدة $durationText. الدورة $cycle من $totalCycles';

  static String ttsSlowWalk(String durationText) =>
      'انتقل للمشي البطيء للراحة لمدة $durationText';

  static String ttsCooldown(String durationText) =>
      'ابدأ مرحلة التهدئة بالمشي البطيء لمدة $durationText';

  static const String ttsCompleted = 'أحسنت، انتهى التمرين بنجاح';

  // Format duration in natural Arabic for TTS
  static String formatDurationArabic(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final parts = <String>[];

    if (minutes > 0) {
      if (minutes == 1) {
        parts.add('دقيقة واحدة');
      } else if (minutes == 2) {
        parts.add('دقيقتين');
      } else if (minutes >= 3 && minutes <= 10) {
        parts.add('$minutes دقائق');
      } else {
        parts.add('$minutes دقيقة');
      }
    }

    if (seconds > 0) {
      if (seconds == 1) {
        parts.add('ثانية واحدة');
      } else if (seconds == 2) {
        parts.add('ثانيتين');
      } else if (seconds >= 3 && seconds <= 10) {
        parts.add('$seconds ثوانٍ');
      } else {
        parts.add('$seconds ثانية');
      }
    }

    if (parts.isEmpty) return 'صفر ثانية';
    return parts.join(' و ');
  }
}
