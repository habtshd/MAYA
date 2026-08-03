import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/add_student_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class Step4SupportDocs extends ConsumerWidget {
  const Step4SupportDocs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addStudentProvider);
    final notifier = ref.read(addStudentProvider.notifier);
    final support = state.draft.support;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Support & Documents',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Additional requirements and required paperwork.',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.textTheme.bodyMedium?.color)),
        const SizedBox(height: 48),

        Text('Student Support',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text('Does this student require additional support?',
            style: theme.textTheme.bodyLarge),
        const SizedBox(height: 24),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _SupportOptionCard(
              label: 'No additional support identified',
              isSelected: !support.hasActivePlan,
              onTap: () => notifier.updateSupportRecord(
                  support.copyWith(hasActivePlan: false, type: '')),
              theme: theme,
            ),
            _SupportOptionCard(
              label: 'Learning support',
              isSelected: support.hasActivePlan && support.type == 'Learning',
              onTap: () => notifier.updateSupportRecord(
                  support.copyWith(hasActivePlan: true, type: 'Learning')),
              theme: theme,
            ),
            _SupportOptionCard(
              label: 'Language support',
              isSelected: support.hasActivePlan && support.type == 'Language',
              onTap: () => notifier.updateSupportRecord(
                  support.copyWith(hasActivePlan: true, type: 'Language')),
              theme: theme,
            ),
            _SupportOptionCard(
              label: 'Therapy or specialist',
              isSelected: support.hasActivePlan && support.type == 'Therapy',
              onTap: () => notifier.updateSupportRecord(
                  support.copyWith(hasActivePlan: true, type: 'Therapy')),
              theme: theme,
            ),
          ],
        ),

        // Progressive disclosure of support details
        if (support.hasActivePlan) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withAlpha(15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryColor.withAlpha(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.assignment_ind,
                        color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text('${support.type} Support Details',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: support.nextReviewDate,
                  decoration: InputDecoration(
                    labelText: 'Plan Review Date (Optional)',
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => notifier
                      .updateSupportRecord(support.copyWith(nextReviewDate: v)),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 48),
        Text('Documents',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),

        _DocumentUploadCard(
          title: 'Student Identification',
          subtitle: 'Required • Passport or National ID',
          icon: Icons.badge_outlined,
          isUploaded: true,
          theme: theme,
        ),
        const SizedBox(height: 16),
        _DocumentUploadCard(
          title: 'Previous Academic Records',
          subtitle: 'Optional • Transcripts from previous school',
          icon: Icons.history_edu,
          isUploaded: false,
          theme: theme,
        ),
        const SizedBox(height: 16),
        _DocumentUploadCard(
          title: 'Medical Documents',
          subtitle: 'Optional • Immunization records',
          icon: Icons.medical_information_outlined,
          isUploaded: false,
          theme: theme,
        ),
      ],
    );
  }
}

class _SupportOptionCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;

  const _SupportOptionCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withAlpha(20)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : theme.dividerColor.withAlpha(25),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primaryColor : theme.dividerColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? AppTheme.primaryColor
                    : theme.textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentUploadCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isUploaded;
  final ThemeData theme;

  const _DocumentUploadCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isUploaded,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUploaded
              ? Colors.green.withAlpha(50)
              : theme.dividerColor.withAlpha(25),
          width: isUploaded ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUploaded
                  ? Colors.green.withAlpha(25)
                  : theme.primaryColor.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon,
                color: isUploaded ? Colors.green : theme.primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (isUploaded)
            const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 20),
                SizedBox(width: 8),
                Text('Uploaded',
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            )
          else
            OutlinedButton.icon(
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Upload'),
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
        ],
      ),
    );
  }
}
