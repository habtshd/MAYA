import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/admin/academics/grades/data/models/grade_model.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/providers/grades_provider.dart';

class GradesGradebookMatrix extends ConsumerWidget {
  const GradesGradebookMatrix({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gradesProvider);
    final theme = Theme.of(context);
    final grades = ref.read(gradesProvider.notifier).filteredGrades;
    final assessments = state.assessments;

    if (state.isLoading && grades.isEmpty) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    if (grades.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.grading_outlined,
                  size: 48, color: Colors.grey.withAlpha(100)),
              const SizedBox(height: 16),
              Text('No academic records found',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    // Transform flat list of GradeEntryModels into a matrix keyed by studentId
    final Map<String, Map<String, GradeEntryModel>> studentGrades = {};
    final Map<String, String> studentNames = {};

    for (var grade in grades) {
      if (!studentGrades.containsKey(grade.studentId)) {
        studentGrades[grade.studentId] = {};
        studentNames[grade.studentId] = grade.studentName;
      }
      studentGrades[grade.studentId]![grade.assessmentId] = grade;
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(theme.colorScheme.surface),
            showCheckboxColumn: false,
            columns: [
              const DataColumn(
                  label: Text('Student',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              const DataColumn(
                  label: Text('Overall Average',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              ...assessments.map((a) => DataColumn(
                    label: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('${a.subject} (${a.maxScore.toInt()} pts)',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 10)),
                      ],
                    ),
                  )),
            ],
            rows: studentGrades.keys.map((studentId) {
              final studentMap = studentGrades[studentId]!;
              final studentName = studentNames[studentId]!;

              // Calculate average
              double totalPercentage = 0;
              int count = 0;
              studentMap.forEach((_, grade) {
                totalPercentage += grade.percentage;
                count++;
              });
              final average = count > 0 ? totalPercentage / count : 0.0;

              return DataRow(
                onSelectChanged: (_) =>
                    context.push('/grades/students/$studentId'),
                cells: [
                  DataCell(
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: theme.primaryColor.withAlpha(20),
                          child: Text(studentName.substring(0, 1),
                              style: TextStyle(
                                  color: theme.primaryColor, fontSize: 10)),
                        ),
                        const SizedBox(width: 12),
                        Text(studentName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getColorForGrade(average).withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${average.toStringAsFixed(1)}%',
                          style: TextStyle(
                              color: _getColorForGrade(average),
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  ...assessments.map((a) {
                    final grade = studentMap[a.id];
                    if (grade == null) {
                      return const DataCell(
                          Text('-', style: TextStyle(color: Colors.grey)));
                    }
                    return DataCell(
                      InkWell(
                        onTap: () {
                          // Quick edit modal could open here
                        },
                        child: Text('${grade.score.toInt()}',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _getColorForGrade(grade.percentage))),
                      ),
                    );
                  }),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Color _getColorForGrade(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.blue;
    if (percentage >= 70) return Colors.orange;
    return Colors.red;
  }
}
