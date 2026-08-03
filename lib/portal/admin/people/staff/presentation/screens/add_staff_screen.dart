import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/providers/add_staff_provider.dart';

class AddStaffScreen extends ConsumerWidget {
  const AddStaffScreen({super.key});

  final List<String> _stepTitles = const [
    'Personal Details',
    'Employment Info',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addStaffProvider);
    final notifier = ref.read(addStaffProvider.notifier);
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
          tooltip: 'Back to Staff',
        ),
        title: const Text('Add Staff',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHorizontalStepper(state, notifier, theme),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: _buildCurrentStep(
                      state.currentStep, state, notifier, theme),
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
      AddStaffState state, AddStaffNotifier notifier, ThemeData theme) {
    return Container(
      width: double.infinity,
      color: theme.cardColor,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Row(
            children: List.generate(_stepTitles.length * 2 - 1, (index) {
              if (index % 2 != 0) {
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

  Widget _buildCurrentStep(int step, AddStaffState state,
      AddStaffNotifier notifier, ThemeData theme) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: step == 0
          ? _buildStep1(state, notifier, theme)
          : _buildStep2(state, notifier, theme),
    );
  }

  Widget _buildStep1(
      AddStaffState state, AddStaffNotifier notifier, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Personal Details',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Enter the basic identity and contact details.',
            style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 24),
        if (state.validationErrors.isNotEmpty && state.currentStep == 0)
          _buildErrorBanner(state.validationErrors.values.first),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: 'First Name *',
                initialValue: state.draft.firstName,
                onChanged: (val) => notifier.updateField(firstName: val),
                errorText: state.validationErrors['firstName'],
                theme: theme,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                label: 'Last Name *',
                initialValue: state.draft.lastName,
                onChanged: (val) => notifier.updateField(lastName: val),
                errorText: state.validationErrors['lastName'],
                theme: theme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Email *',
          initialValue: state.draft.email,
          onChanged: (val) => notifier.updateField(email: val),
          errorText: state.validationErrors['email'],
          theme: theme,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Phone Number',
          initialValue: state.draft.phone,
          onChanged: (val) => notifier.updateField(phone: val),
          theme: theme,
        ),
      ],
    );
  }

  Widget _buildStep2(
      AddStaffState state, AddStaffNotifier notifier, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Employment Info',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Assign roles and departments.',
            style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 24),
        if (state.validationErrors.isNotEmpty && state.currentStep == 1)
          _buildErrorBanner(state.validationErrors.values.first),
        _buildTextField(
          label: 'Job Title *',
          initialValue: state.draft.jobTitle,
          onChanged: (val) => notifier.updateField(jobTitle: val),
          errorText: state.validationErrors['jobTitle'],
          theme: theme,
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: 'Department *',
          value: state.draft.department.isEmpty ? null : state.draft.department,
          items: const [
            'Administration',
            'IT',
            'Finance',
            'Front Office',
            'Facilities',
            'Transport'
          ],
          onChanged: (val) => notifier.updateField(department: val),
          errorText: state.validationErrors['department'],
          theme: theme,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                label: 'Employment Status',
                value: state.draft.employmentStatus,
                items: const ['Full-time', 'Part-time', 'Contract'],
                onChanged: (val) => notifier.updateField(employmentStatus: val),
                theme: theme,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                label: 'Location',
                initialValue: state.draft.workLocation,
                onChanged: (val) => notifier.updateField(workLocation: val),
                theme: theme,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withAlpha(50)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
              child: Text(message, style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required Function(String) onChanged,
    String? errorText,
    required ThemeData theme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: initialValue,
          onChanged: onChanged,
          decoration: InputDecoration(
            errorText: errorText,
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.primaryColor),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    String? errorText,
    required ThemeData theme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          onChanged: onChanged,
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          decoration: InputDecoration(
            errorText: errorText,
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation(BuildContext context, AddStaffState state,
      AddStaffNotifier notifier, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border:
            Border(top: BorderSide(color: theme.dividerColor.withAlpha(25))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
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
              if (state.currentStep < 1)
                ElevatedButton(
                  onPressed: () => notifier.nextStep(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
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
                  label: Text(state.isSaving ? 'Saving...' : 'Confirm Details'),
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
      BuildContext context, AddStaffState state, ThemeData theme) {
    final s = state.draft;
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
              Text('Staff successfully added',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.green)),
              const SizedBox(height: 16),
              Text(s.fullName,
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('${s.jobTitle} • ${s.department}',
                  style:
                      theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  onPressed: () => context.go('/staff/${s.id}'),
                  child: const Text('View Staff Profile'),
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
                    context.push('/staff/add');
                  },
                  child: const Text('Add Another Staff'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Return to Staff'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
