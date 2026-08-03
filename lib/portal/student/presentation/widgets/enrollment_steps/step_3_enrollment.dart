import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/add_student_provider.dart';

class Step3Enrollment extends ConsumerWidget {
  const Step3Enrollment({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addStudentProvider);
    final notifier = ref.read(addStudentProvider.notifier);
    final s = state.draft.student;
    final theme = Theme.of(context);
    final errors = state.validationErrors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Where will this student begin?',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Set the student\'s academic placement.',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: theme.textTheme.bodyMedium?.color)),
              const SizedBox(height: 48),
              _buildSelectionSection(
                title: 'Academic Year',
                error: errors['academicYear'],
                theme: theme,
                options: const ['2025 / 2026', '2026 / 2027', '2027 / 2028'],
                selectedValue: s.academicYear,
                onSelected: (v) => notifier.updateStudentField(academicYear: v),
              ),
              const SizedBox(height: 32),
              _buildSelectionSection(
                title: 'Grade',
                error: errors['grade'],
                theme: theme,
                options: const [
                  'Grade 1',
                  'Grade 2',
                  'Grade 3',
                  'Grade 4',
                  'Grade 5',
                  'Grade 6',
                  'Grade 7',
                  'Grade 8'
                ],
                selectedValue: s.grade,
                onSelected: (v) => notifier.updateStudentField(grade: v),
              ),
              const SizedBox(height: 32),
              _buildSelectionSection(
                title: 'Class (Optional)',
                error: null,
                theme: theme,
                options: s.grade.isEmpty
                    ? []
                    : [
                        '${s.grade.split(' ').last}A',
                        '${s.grade.split(' ').last}B',
                        '${s.grade.split(' ').last}C'
                      ],
                selectedValue: s.section,
                onSelected: (v) => notifier.updateStudentField(section: v),
                emptyMessage: 'Select a grade first to see available classes',
              ),
            ],
          ),
        ),
        const SizedBox(width: 48),
        Expanded(
          flex: 1,
          child: _buildEnrollmentSummary(s, theme),
        ),
      ],
    );
  }

  Widget _buildSelectionSection({
    required String title,
    required String? error,
    required ThemeData theme,
    required List<String> options,
    required String selectedValue,
    required Function(String) onSelected,
    String? emptyMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (error != null) ...[
              const SizedBox(width: 12),
              Text(error,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ]
          ],
        ),
        const SizedBox(height: 16),
        if (options.isEmpty && emptyMessage != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Text(emptyMessage,
                style: TextStyle(color: theme.textTheme.bodySmall?.color)),
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: options.map((option) {
              final isSelected = selectedValue == option;
              return InkWell(
                onTap: () => onSelected(option),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.primaryColor.withAlpha(20)
                        : theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? theme.primaryColor
                          : theme.dividerColor.withAlpha(25),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? theme.primaryColor
                          : theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildEnrollmentSummary(student, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enrollment Summary',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _SummaryRow(
              label: 'Academic Year',
              value: student.academicYear.isEmpty ? '—' : student.academicYear,
              theme: theme),
          const Divider(height: 32),
          _SummaryRow(
              label: 'Grade',
              value: student.grade.isEmpty ? '—' : student.grade,
              theme: theme),
          const Divider(height: 32),
          _SummaryRow(
              label: 'Class',
              value: student.section.isEmpty
                  ? 'Pending Placement'
                  : student.section,
              theme: theme),
          const Divider(height: 32),
          _SummaryRow(label: 'Status', value: 'Draft', theme: theme),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;

  const _SummaryRow(
      {required this.label, required this.value, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.textTheme.bodySmall?.color)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
