import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/providers/grades_provider.dart';

class StudentGradeDetailScreen extends ConsumerWidget {
  final String studentId;
  const StudentGradeDetailScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final gradesState = ref.watch(gradesProvider);

    // Filter grades for this student
    final studentGrades =
        gradesState.grades.where((g) => g.studentId == studentId).toList();

    final studentName = studentGrades.isNotEmpty
        ? studentGrades.first.studentName
        : 'Student ID: $studentId';
    final avatarUrl =
        studentGrades.isNotEmpty ? studentGrades.first.avatarUrl : null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Student Academic Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(theme, studentName, avatarUrl),
                const SizedBox(height: 24),
                Text('Subject Performance',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Expanded(
                  child: _buildGradesList(
                      context, theme, gradesState.isLoading, studentGrades),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, String studentName, String? avatarUrl) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: theme.primaryColor.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: theme.primaryColor.withAlpha(30),
              backgroundImage:
                  avatarUrl != null ? NetworkImage(avatarUrl) : null,
              child: avatarUrl == null
                  ? Icon(Icons.person, size: 32, color: theme.primaryColor)
                  : null,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(studentName,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Academic Year 2025/26 • Term 2',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesList(BuildContext context, ThemeData theme, bool isLoading,
      List studentGrades) {
    if (isLoading && studentGrades.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (studentGrades.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withAlpha(25)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_outlined,
                  size: 64, color: Colors.grey.withAlpha(150)),
              const SizedBox(height: 16),
              const Text('No grades found for this student',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    // Group by subject
    final Map<String, List> gradesBySubject = {};
    for (var grade in studentGrades) {
      gradesBySubject.putIfAbsent(grade.subject, () => []).add(grade);
    }

    return ListView.builder(
      itemCount: gradesBySubject.length,
      itemBuilder: (context, index) {
        final subject = gradesBySubject.keys.elementAt(index);
        final grades = gradesBySubject[subject]!;

        // Calculate average for subject
        double totalPercentage = 0;
        int gradedCount = 0;
        for (var g in grades) {
          if (g.maxScore > 0) {
            totalPercentage += g.percentage;
            gradedCount++;
          }
        }
        final avgPercentage =
            gradedCount > 0 ? totalPercentage / gradedCount : 0.0;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ExpansionTile(
            title: Text(subject,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('$gradedCount assessments'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getColorForPercentage(avgPercentage).withAlpha(30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${avgPercentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _getColorForPercentage(avgPercentage),
                ),
              ),
            ),
            children: grades.map((g) {
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                title: Text(g.assessmentName),
                subtitle: Text(
                    'Status: ${g.status}${g.feedback != null && g.feedback!.isNotEmpty ? '\nFeedback: ${g.feedback}' : ''}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${g.score} / ${g.maxScore}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(g.letterGrade,
                        style: TextStyle(
                            color: _getColorForPercentage(g.percentage))),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Color _getColorForPercentage(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 70) return Colors.blue;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }
}
