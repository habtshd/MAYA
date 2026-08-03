import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/providers/grades_provider.dart';

class GradeEntryScreen extends ConsumerStatefulWidget {
  const GradeEntryScreen({super.key});

  @override
  ConsumerState<GradeEntryScreen> createState() => _GradeEntryScreenState();
}

class _GradeEntryScreenState extends ConsumerState<GradeEntryScreen> {
  String _selectedClass = 'Grade 10 - A';
  String _selectedAssessment = 'AS1';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(gradesProvider);
    final notifier = ref.read(gradesProvider.notifier);

    final assessments =
        state.assessments.where((a) => a.classId == _selectedClass).toList();
    final gradesToEdit = state.grades
        .where((g) =>
            g.classId == _selectedClass &&
            g.assessmentId == _selectedAssessment)
        .toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Enter Grades'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor.withAlpha(25)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Class', border: OutlineInputBorder()),
                          initialValue: _selectedClass,
                          items: ['Grade 9 - A', 'Grade 10 - A', 'Grade 11 - B']
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (val) => setState(() {
                            _selectedClass = val!;
                            final nextAssessments = state.assessments
                                .where((a) => a.classId == _selectedClass)
                                .toList();
                            if (nextAssessments.isNotEmpty) {
                              _selectedAssessment = nextAssessments.first.id;
                            } else {
                              _selectedAssessment = '';
                            }
                          }),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Assessment',
                              border: OutlineInputBorder()),
                          initialValue: assessments.isNotEmpty
                              ? _selectedAssessment
                              : null,
                          items: assessments
                              .map((a) => DropdownMenuItem(
                                  value: a.id, child: Text(a.name)))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedAssessment = val!),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: gradesToEdit.isEmpty
                      ? const Center(
                          child: Text('No students found for this assessment.'))
                      : ListView.builder(
                          itemCount: gradesToEdit.length,
                          itemBuilder: (context, index) {
                            final grade = gradesToEdit[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: theme.dividerColor.withAlpha(25)),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Colors.blue.withAlpha(50),
                                    child: Text(
                                        grade.studentName.substring(0, 1),
                                        style: const TextStyle(
                                            color: Colors.blue)),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 2,
                                    child: Text(grade.studentName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: TextFormField(
                                      initialValue: grade.score.toString(),
                                      decoration: InputDecoration(
                                        labelText:
                                            'Score (Max ${grade.maxScore})',
                                        border: const OutlineInputBorder(),
                                        isDense: true,
                                      ),
                                      keyboardType: TextInputType.number,
                                      onFieldSubmitted: (val) {
                                        final score = double.tryParse(val) ?? 0;
                                        notifier.updateGrade(grade.id, score,
                                            'Draft', grade.feedback);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withAlpha(20),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                        '${grade.percentage.toStringAsFixed(1)}% - ${grade.letterGrade}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed: () => context.pop(),
                        child: const Text('Cancel')),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        // In a real app, this would iterate over unsaved controller states.
                        // Here, optimistic updates happen on field submission.
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Grades saved as Draft.')));
                        context.pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                      ),
                      child: const Text('Save & Publish'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
