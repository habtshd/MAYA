import 'package:flutter/material.dart';
import '../../../data/models/student_model.dart';
import '../../../../../core/theme/app_theme.dart';

class AcademicTab extends StatelessWidget {
  final StudentDetails details;
  const AcademicTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = details.student;

    // Simulate an insight
    final mathGrade = details.grades.firstWhere(
        (g) => g.subject == 'Mathematics',
        orElse: () =>
            GradeEntry(subject: 'Math', score: 0, letter: 'F', teacher: ''));
    const insight =
        "Mathematics performance improved by 14% over the last two terms.";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAIInsightCard(theme, insight),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  flex: 2,
                  child: _buildCurrentGradesCard(theme, details.grades)),
              const SizedBox(width: 24),
              Expanded(flex: 1, child: _buildGpaCard(theme, student.gpa)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightCard(ThemeData theme, String insight) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withAlpha(50)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome,
              color: AppTheme.primaryColor, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Academic Insight',
                    style: theme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(insight, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentGradesCard(ThemeData theme, List<GradeEntry> grades) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current Term Grades',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 32),
          if (grades.isEmpty) const Text('No grades posted.'),
          ...grades.map((g) => Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.subject,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Teacher: ${g.teacher}',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: g.score / 100,
                          minHeight: 12,
                          backgroundColor: theme.dividerColor.withAlpha(25),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(g.score >= 90
                                  ? Colors.green
                                  : g.score >= 75
                                      ? Colors.orange
                                      : Colors.red),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 60,
                      child: Text('${g.score}%',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                          textAlign: TextAlign.right),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 40,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.dividerColor.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(g.letter,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildGpaCard(ThemeData theme, double gpa) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Cumulative GPA',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: gpa / 4.0,
                  strokeWidth: 12,
                  backgroundColor: theme.dividerColor.withAlpha(25),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primaryColor),
                ),
              ),
              Text(gpa.toStringAsFixed(2),
                  style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Top 15% of class',
              style:
                  TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
