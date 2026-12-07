import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/models/workout_profile.dart';
import '../providers/profiles_provider.dart';
import '../providers/settings_provider.dart';
import 'profile_editor_screen.dart';

class ProfilesScreen extends StatelessWidget {
  final VoidCallback onProfileSelected;

  const ProfilesScreen({super.key, required this.onProfileSelected});

  @override
  Widget build(BuildContext context) {
    final profilesProv = context.watch<ProfilesProvider>();
    final settingsProv = context.read<SettingsProvider>();

    if (profilesProv.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: profilesProv.profiles.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final profile = profilesProv.profiles[index];
          final isSelected = profilesProv.selectedProfile?.id == profile.id;

          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: isSelected
                  ? BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2.5,
                    )
                  : BorderSide.none,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () async {
                await profilesProv.selectProfile(profile, settingsProv);
                onProfileSelected();
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            profile.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: 'تعديل البرنامج',
                          onPressed: () => _openEditor(context, profile: profile),
                        ),
                        if (!profile.isDefault)
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            tooltip: 'حذف البرنامج',
                            onPressed: () => _confirmDelete(
                              context,
                              profile,
                              profilesProv,
                              settingsProv,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Badge(
                          text:
                              'الكل: ${TimeFormatter.formatMinutesShort(profile.totalDurationSeconds)}',
                        ),
                        _Badge(
                          text:
                              'إحماء: ${TimeFormatter.formatMMSS(profile.warmupSeconds)}',
                        ),
                        _Badge(
                          text:
                              'سريع: ${TimeFormatter.formatMMSS(profile.fastSeconds)}',
                        ),
                        _Badge(
                          text:
                              'بطيء: ${TimeFormatter.formatMMSS(profile.slowSeconds)}',
                        ),
                        _Badge(
                          text:
                              'تهدئة: ${TimeFormatter.formatMMSS(profile.cooldownSeconds)}',
                        ),
                        _Badge(text: '${profile.cycles} دورات'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'برنامج جديد',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _openEditor(BuildContext context, {WorkoutProfile? profile}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileEditorScreen(existingProfile: profile),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WorkoutProfile profile,
    ProfilesProvider profilesProv,
    SettingsProvider settingsProv,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف البرنامج'),
        content: Text('هل تريد حذف "${profile.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm == true && profile.id != null) {
      await profilesProv.deleteProfile(profile.id!, settingsProv);
    }
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
