import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/time_formatter.dart';
import '../../domain/models/workout_profile.dart';
import '../providers/profiles_provider.dart';
import '../providers/settings_provider.dart';

class ProfileEditorScreen extends StatefulWidget {
  final WorkoutProfile? existingProfile;

  const ProfileEditorScreen({super.key, this.existingProfile});

  @override
  State<ProfileEditorScreen> createState() => _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends State<ProfileEditorScreen> {
  late TextEditingController _nameController;
  late int _warmupSec;
  late int _fastSec;
  late int _slowSec;
  late int _cooldownSec;
  late int _cycles;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProfile;
    _nameController = TextEditingController(text: p?.name ?? 'برنامج مخصص');
    _warmupSec = p?.warmupSeconds ?? 180;
    _fastSec = p?.fastSeconds ?? 180;
    _slowSec = p?.slowSeconds ?? 120;
    _cooldownSec = p?.cooldownSeconds ?? 180;
    _cycles = p?.cycles ?? 5;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  int get _totalSec =>
      _warmupSec + (_cycles * (_fastSec + _slowSec)) + _cooldownSec;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingProfile == null ? 'برنامج جديد' : 'تعديل البرنامج',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'اسم البرنامج',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Live Total Duration Summary Card
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text('المدة الكلية', style: TextStyle(fontSize: 13)),
                      Text(
                        TimeFormatter.formatTotalDuration(_totalSec),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('إجمالي المشي السريع',
                          style: TextStyle(fontSize: 13)),
                      Text(
                        TimeFormatter.formatTotalDuration(_cycles * _fastSec),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          _DurationPickerTile(
            title: 'الإحماء (مشي بطيء)',
            seconds: _warmupSec,
            allowZero: true,
            onChanged: (v) => setState(() => _warmupSec = v),
          ),
          _DurationPickerTile(
            title: 'المشي السريع جداً',
            seconds: _fastSec,
            allowZero: false,
            onChanged: (v) => setState(() => _fastSec = v),
          ),
          _DurationPickerTile(
            title: 'المشي البطيء (الراحة)',
            seconds: _slowSec,
            allowZero: true,
            onChanged: (v) => setState(() => _slowSec = v),
          ),
          _DurationPickerTile(
            title: 'التهدئة (مشي بطيء)',
            seconds: _cooldownSec,
            allowZero: true,
            onChanged: (v) => setState(() => _cooldownSec = v),
          ),

          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'عدد الدورات (التكرار)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: _cycles > 1
                            ? () => setState(() => _cycles--)
                            : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '$_cycles',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _cycles < 30
                            ? () => setState(() => _cycles++)
                            : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ البرنامج'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال اسم للبرنامج')),
      );
      return;
    }

    final profile = WorkoutProfile(
      id: widget.existingProfile?.id,
      name: name,
      warmupSeconds: _warmupSec,
      fastSeconds: _fastSec,
      slowSeconds: _slowSec,
      cooldownSeconds: _cooldownSec,
      cycles: _cycles,
      isDefault: widget.existingProfile?.isDefault ?? false,
    );

    final profilesProv = context.read<ProfilesProvider>();
    final settingsProv = context.read<SettingsProvider>();
    await profilesProv.saveProfile(profile, settingsProv);

    if (mounted) Navigator.of(context).pop();
  }
}

class _DurationPickerTile extends StatelessWidget {
  final String title;
  final int seconds;
  final bool allowZero;
  final ValueChanged<int> onChanged;

  const _DurationPickerTile({
    required this.title,
    required this.seconds,
    required this.allowZero,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  TimeFormatter.formatMMSS(seconds),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StepRow(
                    label: 'دقائق',
                    value: mins,
                    onDec: mins > 0
                        ? () {
                            final next = ((mins - 1) * 60) + secs;
                            if (allowZero || next >= 10) onChanged(next);
                          }
                        : null,
                    onInc: mins < 59
                        ? () => onChanged(((mins + 1) * 60) + secs)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StepRow(
                    label: 'ثوانٍ',
                    value: secs,
                    onDec: () {
                      final next = seconds - 15;
                      if (next >= (allowZero ? 0 : 15)) onChanged(next);
                    },
                    onInc: () {
                      final next = seconds + 15;
                      if (next <= 3599) onChanged(next);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onDec;
  final VoidCallback? onInc;

  const _StepRow({
    required this.label,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onDec,
            icon: const Icon(Icons.remove_circle_outline_rounded),
            visualDensity: VisualDensity.compact,
          ),
          Column(
            children: [
              Text(
                '$value',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
          IconButton(
            onPressed: onInc,
            icon: const Icon(Icons.add_circle_outline_rounded),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
