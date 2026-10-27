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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E7EB),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: displayTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: displayIconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.titleLarge?.color ?? (isDark ? Colors.white : const Color(0xFF111827)),
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
