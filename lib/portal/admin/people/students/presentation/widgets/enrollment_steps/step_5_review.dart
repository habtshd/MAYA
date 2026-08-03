import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/add_student_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class Step5Review extends ConsumerWidget {
  const Step5Review({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addStudentProvider);
    final notifier = ref.read(addStudentProvider.notifier);
    final s = state.draft.student;
    final support = state.draft.support;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Review student enrollment',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
            'Everything looks good? Review the information before creating the student record.',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.textTheme.bodyMedium?.color)),
        const SizedBox(height: 48),
        _buildSummarySection(
          context: context,
          theme: theme,
          title: 'STUDENT',
          stepIndex: 0,
          notifier: notifier,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.fullName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(
                  '${s.gender.isNotEmpty ? s.gender : 'Gender not specified'} • DOB: ${s.dob.isNotEmpty ? s.dob : 'Not specified'}',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                  'Nationality: ${s.nationality.isNotEmpty ? s.nationality : 'Not specified'}',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildSummarySection(
          context: context,
          theme: theme,
          title: 'FAMILY',
          stepIndex: 1,
          notifier: notifier,
          content: Text('${s.guardians.length} guardian(s) added',
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        const SizedBox(height: 24),
        _buildSummarySection(
          context: context,
          theme: theme,
          title: 'ENROLLMENT',
          stepIndex: 2,
          notifier: notifier,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  '${s.grade.isNotEmpty ? s.grade : 'Grade Pending'} ${s.section.isNotEmpty ? s.section : ''}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(
                  'Academic Year: ${s.academicYear.isNotEmpty ? s.academicYear : 'Not specified'}',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text('New Student', style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildSummarySection(
          context: context,
          theme: theme,
          title: 'SUPPORT',
          stepIndex: 3,
          notifier: notifier,
          content: Text(
            support.hasActivePlan
                ? '${support.type} support identified'
                : 'No additional support currently identified',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 24),
        _buildSummarySection(
          context: context,
          theme: theme,
          title: 'DOCUMENTS',
          stepIndex: 3, // Docs is on step 3 now
          notifier: notifier,
          content: const Text('1 document uploaded',
              style: TextStyle(fontWeight: FontWeight.w500)),
        ),
        const SizedBox(height: 48),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withAlpha(15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppTheme.primaryColor),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'You\'re about to create a student record for ${s.fullName} in ${s.grade}${s.section} for the ${s.academicYear} academic year.',
                  style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummarySection({
    required BuildContext context,
    required ThemeData theme,
    required String title,
    required int stepIndex,
    required AddStudentNotifier notifier,
    required Widget content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.dividerColor, letterSpacing: 1.5)),
                const SizedBox(height: 12),
                content,
              ],
            ),
          ),
          TextButton(
            onPressed: () => notifier.jumpToStep(stepIndex),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Edit'),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
