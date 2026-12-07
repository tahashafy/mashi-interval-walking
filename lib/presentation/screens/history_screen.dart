import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/utils/time_formatter.dart';
import '../providers/history_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();

    if (history.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Weekly Streak & Summary Card
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 32,
                      color: Colors.deepOrange.shade600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'سلسلة الالتزام الأسبوعية: ${history.weeklyStreak} أسابيع',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      label: 'الجلسات',
                      value: '${history.totalWorkouts}',
                    ),
                    _StatItem(
                      label: 'إجمالي الدقائق',
                      value: '${history.totalMinutes}',
                    ),
                    _StatItem(
                      label: 'مشي سريع',
                      value: '${history.totalFastMinutes} د',
                    ),
                    _StatItem(
                      label: 'الخطوات',
                      value: '${history.totalSteps}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'سجل التمارين السابقة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),

        if (history.sessions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 54,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'لا توجد جلسات مكتملة بعد.\nابدأ أول تمرين مشي متقطع اليوم!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15),
                  ),
                ],
              ),
            ),
          )
        else
          ...history.sessions.map((s) {
            final dateStr =
                DateFormat('yyyy/MM/dd • hh:mm a', 'ar').format(s.completedAt);
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.14),
                  child: Icon(
                    Icons.directions_walk_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(
                  s.profileName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(dateStr, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(
                      'المدة: ${TimeFormatter.formatTotalDuration(s.totalSeconds)} • '
                      'سريع: ${s.fastWalkSeconds ~/ 60} د • '
                      '${s.steps} خطوة • '
                      '${s.distanceKm.toStringAsFixed(2)} كم • '
                      '${s.caloriesBurned.round()} سُعرة',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () {
                    if (s.id != null) history.deleteSession(s.id!);
                  },
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
