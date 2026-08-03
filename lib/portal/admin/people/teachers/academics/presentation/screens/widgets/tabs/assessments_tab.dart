import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';

class AcademicsAssessmentsTab extends ConsumerWidget {
  const AcademicsAssessmentsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final assessmentsAsync = ref.watch(assessmentsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('Schedule Assessment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.cardColor,
                  foregroundColor: AppTheme.primaryColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  side: BorderSide(color: theme.dividerColor.withAlpha(25)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: assessmentsAsync.when(
            data: (assessments) {
              if (assessments.isEmpty) {
                return const Center(child: Text('No assessments scheduled.'));
              }

              final upcoming =
                  assessments.where((a) => a.status == 'Upcoming').toList();
              final completed =
                  assessments.where((a) => a.status == 'Completed').toList();

              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (upcoming.isNotEmpty) ...[
                      Text('Upcoming Assessments',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _buildAssessmentsTable(upcoming, theme),
                      const SizedBox(height: 32),
                    ],
                    if (completed.isNotEmpty) ...[
                      Text('Completed Assessments',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _buildAssessmentsTable(completed, theme),
                    ],
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _buildAssessmentsTable(assessments, ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1000),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              columns: const [
                DataColumn(
                    label: Text('Assessment',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Type',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Subject',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Grade & Class',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Date',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Teacher',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('')),
              ],
              rows: assessments.map<DataRow>((a) {
                return DataRow(
                  cells: [
                    DataCell(Text(a.title,
                        style: const TextStyle(fontWeight: FontWeight.bold))),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(a.type,
                          style: const TextStyle(
                              color: Colors.blue, fontSize: 12)),
                    )),
                    DataCell(Text(a.subject)),
                    DataCell(Text('${a.gradeLevel} • ${a.className}')),
                    DataCell(Text(
                        '${a.date.year}-${a.date.month.toString().padLeft(2, '0')}-${a.date.day.toString().padLeft(2, '0')}')),
                    DataCell(Text(a.teacher)),
                    DataCell(
                      TextButton(onPressed: () {}, child: const Text('View')),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
