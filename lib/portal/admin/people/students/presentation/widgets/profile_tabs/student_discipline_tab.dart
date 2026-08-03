import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/service/discipline/presentation/providers/discipline_provider.dart';

class StudentDisciplineTab extends ConsumerWidget {
  final String studentId;

  const StudentDisciplineTab({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(studentDisciplineProvider(studentId));

    return recordsAsync.when(
      data: (records) {
        if (records.isEmpty) {
          return const Center(
              child: Text('No disciplinary records found for this student.'));
        }

        // Sort by date descending
        final sortedRecords = List.of(records)
          ..sort((a, b) => b.date.compareTo(a.date));

        return ListView.separated(
          padding: const EdgeInsets.all(24.0),
          itemCount: sortedRecords.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final record = sortedRecords[index];
            final isMerit = record.type == 'Merit';
            final isInfraction = record.type == 'Infraction';

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isMerit
                    ? Colors.green.shade100
                    : isInfraction
                        ? Colors.red.shade100
                        : Colors.orange.shade100,
                child: Icon(
                  isMerit
                      ? Icons.thumb_up
                      : isInfraction
                          ? Icons.error
                          : Icons.warning,
                  color: isMerit
                      ? Colors.green
                      : isInfraction
                          ? Colors.red
                          : Colors.orange,
                ),
              ),
              title: Text(record.type,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(record.description),
                  const SizedBox(height: 4),
                  Text(
                    'Reported by ${record.reportedBy} on ${DateFormat('MMM d, yyyy').format(record.date)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${record.points > 0 ? '+' : ''}${record.points}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: record.points > 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(record.status,
                      style: TextStyle(
                          fontSize: 10,
                          color: record.status == 'Active'
                              ? Colors.red
                              : Colors.green)),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) =>
          Center(child: Text('Error loading discipline records: $e')),
    );
  }
}
