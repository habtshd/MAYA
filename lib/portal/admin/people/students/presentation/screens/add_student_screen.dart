import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/add_student_provider.dart';

import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/enrollment_steps/step_1_identity.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/enrollment_steps/step_2_family.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/enrollment_steps/step_3_enrollment.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/enrollment_steps/step_4_support_docs.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/enrollment_steps/step_5_review.dart';

class AddStudentScreen extends ConsumerWidget {
  const AddStudentScreen({super.key});

  final List<String> _stepTitles = const [
    'Student',
    'Family',
    'Enrollment',
    'Support & Documents',
    'Review'
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addStudentProvider);
    final notifier = ref.read(addStudentProvider.notifier);
    final theme = Theme.of(context);

    if (state.isComplete) {
      return _buildSuccessState(context, state, theme);
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
          tooltip: 'Back to Students',
        ),
        title: const Text('Add Student',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.cardColor,
        elevation: 0,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Draft'),
            onPressed: state.isSaving
                ? null
                : () {
                    notifier.saveDraft();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Draft saved successfully')));
                  },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          _buildHorizontalStepper(state, notifier, theme),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: _buildCurrentStep(state.currentStep),
                ),
              ),
            ),
          ),
          _buildBottomNavigation(context, state, notifier, theme),
        ],
      ),
    );
  }

  Widget _buildHorizontalStepper(
      AddStudentState state, AddStudentNotifier notifier, ThemeData theme) {
    return Container(
      width: double.infinity,
      color: theme.cardColor,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Row(
            children: List.generate(_stepTitles.length * 2 - 1, (index) {
              if (index % 2 != 0) {
                // Separator line
                return Expanded(
                  child: Container(
                    height: 2,
                    color: theme.dividerColor.withAlpha(25),
                  ),
                );
              }

              final stepIndex = index ~/ 2;
              final isCurrent = stepIndex == state.currentStep;
              final isPast = stepIndex < state.currentStep;

              return InkWell(
                onTap: isPast ? () => notifier.jumpToStep(stepIndex) : null,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8.0, vertical: 4.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCurrent
                              ? AppTheme.primaryColor
                              : (isPast
                                  ? Colors.green
                                  : theme.dividerColor.withAlpha(50)),
                        ),
                        child: isPast
                            ? const Icon(Icons.check,
                                size: 14, color: Colors.white)
                            : (isCurrent
                                ? Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white))
                                : const SizedBox()),
                      ),
                      const SizedBox(width: 8),
                      Text(_stepTitles[stepIndex],
                          style: TextStyle(
                            fontWeight:
                                isCurrent ? FontWeight.bold : FontWeight.normal,
                            color: isCurrent
                                ? AppTheme.primaryColor
                                : theme.textTheme.bodyMedium?.color,
                          )),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(int step) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (step) {
        0 => const Step1Identity(),
        1 => const Step2Family(),
        2 => const Step3Enrollment(),
        3 => const Step4SupportDocs(),
        4 => const Step5Review(),
        _ => const SizedBox(),
      },
    );
  }

  Widget _buildBottomNavigation(BuildContext context, AddStudentState state,
      AddStudentNotifier notifier, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border:
            Border(top: BorderSide(color: theme.dividerColor.withAlpha(25))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (state.currentStep > 0)
                TextButton.icon(
                  onPressed:
                      state.isSaving ? null : () => notifier.previousStep(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16)),
                )
              else
                const SizedBox(),
              if (state.currentStep < 4)
                ElevatedButton(
                  onPressed: () => notifier.nextStep(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Continue'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                )
              else
                ElevatedButton.icon(
                  icon: state.isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.check),
                  label: Text(
                      state.isSaving ? 'Enrolling...' : 'Confirm Enrollment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: state.isSaving ? null : () => notifier.submit(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessState(
      BuildContext context, AddStudentState state, ThemeData theme) {
    final s = state.draft.student;
    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: Colors.green.withAlpha(25), shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 64, color: Colors.green),
              ),
              const SizedBox(height: 32),
              Text('Student successfully enrolled',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.green)),
              const SizedBox(height: 16),
              Text(s.fullName,
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('MIS-${DateTime.now().year}-${s.id.substring(3)}',
                  style:
                      theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                  'Grade ${s.grade} • Class ${s.section.isEmpty ? 'Pending' : s.section}',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  onPressed: () => context.go('/students/${s.id}'),
                  child: const Text('View Student Profile'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  onPressed: () {
                    context.pop();
                    context.push('/students/add');
                  },
                  child: const Text('Add Another Student'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Return to Students'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
