import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/workout_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProv = context.watch<SettingsProvider>();
    final workoutProv = context.watch<WorkoutProvider>();
    final s = settingsProv.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionHeader('التنبيهات أثناء التمرين'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('التوجيه الصوتي بالعربية (TTS)'),
                subtitle: const Text(
                    'نطق التعليمات تلقائياً مع خفض صوت الموسيقى مؤقتاً'),
                secondary: const Icon(Icons.record_voice_over_rounded),
                value: s.voiceEnabled,
                onChanged: settingsProv.toggleVoice,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('نغمات التنبيه والعد التنازلي'),
                subtitle: const Text(
                    'نغمة مميزة للمشي السريع وأخرى للبطيء + تنبيه آخر 3 ثوانٍ'),
                secondary: const Icon(Icons.music_note_rounded),
                value: s.soundEnabled,
                onChanged: settingsProv.toggleSound,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('الاهتزاز الذكي'),
                subtitle: const Text(
                    'اهتزاز مزدوج قوي للسريع، واهتزاز خفيف للبطيء'),
                secondary: const Icon(Icons.vibration_rounded),
                value: s.vibrationEnabled,
                onChanged: settingsProv.toggleVibration,
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        const _SectionHeader('الشاشة والمظهر'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('إبقاء الشاشة مضاءة أثناء التمرين'),
                subtitle: const Text(
                    'مفيد عند تثبيت الهاتف على الذراع أو الحامل'),
                secondary: const Icon(Icons.light_mode_rounded),
                value: s.keepScreenAwake,
                onChanged: (v) => settingsProv.toggleKeepScreenAwake(
                  v,
                  isWorkoutActive: workoutProv.isActive,
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('الوضع الليلي (Dark Mode)'),
                subtitle: const Text(
                    'تباين عالٍ ومريح للعين في المشي المسائي'),
                secondary: const Icon(Icons.dark_mode_rounded),
                value: s.darkMode,
                onChanged: settingsProv.toggleDarkMode,
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        const _SectionHeader('بيانات حساب المسافة والسعرات'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الوزن (كجم)',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Text('${s.weightKg.round()} كجم',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                Slider(
                  min: 40,
                  max: 150,
                  divisions: 110,
                  value: s.weightKg.clamp(40, 150),
                  onChanged: (v) => settingsProv.updateBodyMetrics(weightKg: v),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('طول الخطوة (سم)',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Text('${s.strideCm.round()} سم',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                Slider(
                  min: 50,
                  max: 100,
                  divisions: 50,
                  value: s.strideCm.clamp(50, 100),
                  onChanged: (v) => settingsProv.updateBodyMetrics(strideCm: v),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),
        const _SectionHeader('استقرار المؤقت في الخلفية (أجهزة سامسونج)'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.battery_saver_rounded),
            title: const Text('استثناء التطبيق من توفير البطارية'),
            subtitle: const Text(
              'لضمان استمرار المؤقت والتوجيه الصوتي عند إغلاق الشاشة على هواتف Galaxy A7 وغيرها.',
            ),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: () async {
              await FlutterForegroundTask.requestIgnoreBatteryOptimization();
            },
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
