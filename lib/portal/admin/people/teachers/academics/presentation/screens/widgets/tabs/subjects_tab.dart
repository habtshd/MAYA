import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';

class AcademicsSubjectsTab extends ConsumerStatefulWidget {
  const AcademicsSubjectsTab({super.key});

  @override
  ConsumerState<AcademicsSubjectsTab> createState() =>
      _AcademicsSubjectsTabState();
}

class _AcademicsSubjectsTabState extends ConsumerState<AcademicsSubjectsTab> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subjectsAsync = ref.watch(subjectsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: '🔍 Search subjects by name or code',
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('Add Subject'),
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
          child: subjectsAsync.when(
            data: (subjects) {
              final filtered = subjects.where((s) {
                final q = _searchQuery.toLowerCase();
                return s.name.toLowerCase().contains(q) ||
                    s.code.toLowerCase().contains(q) ||
                    s.department.toLowerCase().contains(q);
              }).toList();

              if (filtered.isEmpty) {
                return const Center(child: Text('No subjects found.'));
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildSubjectsTable(filtered, theme),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectsTable(subjects, ThemeData theme) {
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
              dataRowMaxHeight: 70,
              dataRowMinHeight: 70,
              columns: const [
                DataColumn(
                    label: Text('Subject',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Department',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Grade Levels',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Teachers',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Classes',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Assessment Type',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('')),
              ],
              rows: subjects.map<DataRow>((s) {
                return DataRow(
                  cells: [
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(s.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(s.code,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withAlpha(15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(s.department,
                          style: const TextStyle(
                              color: AppTheme.primaryColor, fontSize: 12)),
                    )),
                    DataCell(Text(s.gradeLevels.length > 3
                        ? '${s.gradeLevels.take(3).join(", ")} ...'
                        : s.gradeLevels.join(", "))),
                    DataCell(Text('${s.teacherCount} Teachers')),
                    DataCell(Text('${s.classCount} Classes')),
                    DataCell(Text(s.assessmentType)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                              onPressed: () {}, child: const Text('Edit')),
                        ],
                      ),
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
