import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';

class AttendanceTab extends StatelessWidget {
  final StudentDetails details;
  const AttendanceTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = details.attendanceRecords;

    if (records.isEmpty) {
      return Center(
          child: Text('No attendance records found.',
              style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        final isPresent = record.status.toLowerCase() == 'present';
        final isAbsent = record.status.toLowerCase() == 'absent';

        Color statusColor =
            isPresent ? Colors.green : (isAbsent ? Colors.red : Colors.orange);
        IconData statusIcon = isPresent
            ? Icons.check_circle
            : (isAbsent ? Icons.cancel : Icons.watch_later);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: statusColor.withAlpha(25),
              child: Icon(statusIcon, color: statusColor),
            ),
            title: Text(record.date,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: record.reason != null ? Text(record.reason!) : null,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                record.status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
