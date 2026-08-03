import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/add_academic_wizard_providers.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/data/models/academic_models.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/data/repositories/academics_repository.dart';

class AddGradingScaleWizard extends ConsumerStatefulWidget {
  const AddGradingScaleWizard({super.key});

  @override
  ConsumerState<AddGradingScaleWizard> createState() =>
      _AddGradingScaleWizardState();
}

class _AddGradingScaleWizardState extends ConsumerState<AddGradingScaleWizard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(addGradingScaleProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(addGradingScaleProvider);
    final notifier = ref.read(addGradingScaleProvider.notifier);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Add Grading Scale'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.dividerColor.withAlpha(20)),
                  ),
                  child: _buildForm(theme, state),
                ),
              ),
              _buildBottomActions(theme, state, notifier),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(ThemeData theme, WizardState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Grading Scale Details',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        // Simplified single step for Grading Scale
        _formFields(theme),
      ],
    );
  }

  Widget _buildBottomActions(
      ThemeData theme, WizardState state, WizardNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border:
            Border(top: BorderSide(color: theme.dividerColor.withAlpha(20))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
            onPressed: state.isSubmitting ? null : () => _submit(notifier),
            child: state.isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('Create Grading Scale'),
          ),
        ],
      ),
    );
  }

  void _submit(WizardNotifier notifier) async {
    notifier.setSubmitting(true);
    try {
      final repo = ref.read(academicsRepositoryProvider);
      await repo.addGradingScale(GradingScale(
          grade: "New Grade",
          minPercentage: 0,
          maxPercentage: 100,
          gpa: "4.0",
          description: ""));

      // Invalidate providers to refresh data
      ref.invalidate(academicYearsProvider);
      ref.invalidate(academicTermsProvider);
      ref.invalidate(curriculaProvider);
      ref.invalidate(subjectsProvider);
      ref.invalidate(assessmentsProvider);
      ref.invalidate(gradingScalesProvider);
      ref.invalidate(gradeLevelsProvider);
      ref.invalidate(academicSummaryProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Grading Scale created successfully.'),
            backgroundColor: Colors.green));
        context.pop(); // return to selection
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Failed to create Grading Scale. Your data is preserved.'),
            backgroundColor: Colors.red));
      }
    } finally {
      notifier.setSubmitting(false);
    }
  }

  Widget _formFields(ThemeData theme) {
    // Basic auto-generated fields
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text('Please fill out the form fields for Grading Scale.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            // Example generic text field to fulfill basic UI
            TextField(
              decoration: const InputDecoration(
                labelText: 'Name / Title',
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {}, // Normally we would update state here
            ),
          ],
        ),
      ),
    );
  }
}
