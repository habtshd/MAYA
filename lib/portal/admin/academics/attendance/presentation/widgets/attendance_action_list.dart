import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/providers/attendance_provider.dart';

class AttendanceActionList extends ConsumerWidget {
  const AttendanceActionList({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attendanceProvider);
    final theme = Theme.of(context);

    // In a real app we'd get filtered records from the provider
    // Using dummy list for this UI implementation based on provider state
    // We assume the provider has state.records, but attendance provider might expose something else.
    // Let's use a dummy list if it doesn't exist, or just use the records directly.
    final records = state.records;

    if (state.isLoading) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    if (records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.how_to_reg,
                  size: 48, color: Colors.grey.withAlpha(100)),
              const SizedBox(height: 16),
              Text('No students found for this date/class',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    if (isMobile) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: records.length,
        itemBuilder: (context, index) {
          final record = records[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: theme.primaryColor.withAlpha(20),
                      child: Text(record.studentName.substring(0, 1),
                          style: TextStyle(color: theme.primaryColor)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record.studentName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${record.grade}-${record.section}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildActionRow(context, ref, record.id, record.status),
              ],
            ),
          );
        },
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: records.length,
        separatorBuilder: (context, index) =>
            Divider(height: 1, color: theme.dividerColor.withAlpha(25)),
        itemBuilder: (context, index) {
          final record = records[index];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.primaryColor.withAlpha(20),
                  child: Text(record.studentName.substring(0, 1),
                      style: TextStyle(color: theme.primaryColor)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.studentName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('${record.grade}-${record.section}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child:
                      _buildActionRow(context, ref, record.id, record.status),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, WidgetRef ref, String recordId,
      String currentStatus) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionChip(ref, recordId, currentStatus, 'Present', Colors.green),
        _buildActionChip(ref, recordId, currentStatus, 'Absent', Colors.red),
        _buildActionChip(ref, recordId, currentStatus, 'Late', Colors.orange),
        _buildActionChip(ref, recordId, currentStatus, 'Excused', Colors.blue),
      ],
    );
  }

  Widget _buildActionChip(WidgetRef ref, String recordId, String currentStatus,
      String targetStatus, Color color) {
    final isSelected = currentStatus == targetStatus;
    return InkWell(
      onTap: () {
        ref
            .read(attendanceProvider.notifier)
            .updateAttendance(recordId, targetStatus);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withAlpha(10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : color.withAlpha(50)),
        ),
        child: Text(
          targetStatus,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
