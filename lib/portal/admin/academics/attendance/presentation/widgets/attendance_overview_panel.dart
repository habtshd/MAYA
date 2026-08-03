import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/providers/attendance_provider.dart';

class AttendanceOverviewPanel extends ConsumerWidget {
  const AttendanceOverviewPanel({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attendanceProvider);
    final theme = Theme.of(context);

    if (state.summary == null) {
      return const SizedBox(
          height: 120, child: Center(child: CircularProgressIndicator()));
    }

    final total = state.summary!.totalStudents;
    final present = state.summary!.present;
    final presentRate = total > 0 ? (present / total) : 0.0;

    final content = [
      Expanded(
        flex: isMobile ? 0 : 1,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: presentRate,
                      strokeWidth: 10,
                      backgroundColor: theme.dividerColor.withAlpha(20),
                      color: Colors.green,
                    ),
                    Center(
                      child: Text(
                        '${(presentRate * 100).toInt()}%',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Attendance Rate',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('$present out of $total students are present today.',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      if (isMobile) const SizedBox(height: 16),
      if (!isMobile) const SizedBox(width: 16),
      Expanded(
        flex: isMobile ? 0 : 2,
        child: Row(
          children: [
            _buildStatCard(context, 'Present', present.toString(), Colors.green,
                Icons.check_circle),
            const SizedBox(width: 16),
            _buildStatCard(context, 'Absent', state.summary!.absent.toString(),
                Colors.red, Icons.cancel),
            const SizedBox(width: 16),
            _buildStatCard(context, 'Late', state.summary!.late.toString(),
                Colors.orange, Icons.watch_later),
            const SizedBox(width: 16),
            _buildStatCard(context, 'Excused',
                state.summary!.excused.toString(), Colors.blue, Icons.info),
          ],
        ),
      ),
    ];

    if (isMobile) {
      return Column(children: content);
    }
    return Row(children: content);
  }

  Widget _buildStatCard(BuildContext context, String label, String value,
      Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: Theme.of(context).dividerColor.withAlpha(25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
