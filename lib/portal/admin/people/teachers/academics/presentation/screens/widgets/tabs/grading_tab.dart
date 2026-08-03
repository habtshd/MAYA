import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';

class AcademicsGradingTab extends ConsumerWidget {
  const AcademicsGradingTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final gradingAsync = ref.watch(gradingScalesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('School Grading System',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: const Text('Configure Scales'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.cardColor,
                  foregroundColor: AppTheme.primaryColor,
                  side: BorderSide(color: theme.dividerColor.withAlpha(25)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          gradingAsync.when(
            data: (scales) {
              if (scales.isEmpty) {
                return const Text('No grading scales defined.');
              }
              return _buildGradingTable(scales, theme);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading grading scales: $e'),
          ),
        ],
      ),
    );
  }

  Widget _buildGradingTable(scales, ThemeData theme) {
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
            constraints: const BoxConstraints(minWidth: 800),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              columns: const [
                DataColumn(
                    label: Text('Letter Grade',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Percentage Range',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('GPA Equivalent',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Description',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: scales.map<DataRow>((s) {
                final isFail = s.grade == 'F' || s.grade == 'E';
                return DataRow(
                  cells: [
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isFail
                            ? Colors.red.withAlpha(20)
                            : AppTheme.primaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(s.grade,
                          style: TextStyle(
                              color:
                                  isFail ? Colors.red : AppTheme.primaryColor,
                              fontWeight: FontWeight.bold)),
                    )),
                    DataCell(Text('${s.minPercentage}% – ${s.maxPercentage}%',
                        style: const TextStyle(fontWeight: FontWeight.w500))),
                    DataCell(Text(s.gpa)),
                    DataCell(Text(s.description,
                        style: const TextStyle(color: Colors.grey))),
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
