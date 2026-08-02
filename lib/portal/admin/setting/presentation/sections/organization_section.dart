import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/widgets/maya_button.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_form_field.dart';

class OrganizationSection extends ConsumerStatefulWidget {
  const OrganizationSection({super.key});

  @override
  ConsumerState<OrganizationSection> createState() =>
      _OrganizationSectionState();
}

class _OrganizationSectionState extends ConsumerState<OrganizationSection> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final org = ref.read(settingsProvider).organizationSettings;
    _nameCtrl = TextEditingController(text: org.schoolName);
    _emailCtrl = TextEditingController(text: org.contactEmail);
    _phoneCtrl = TextEditingController(text: org.contactPhone);
    _addressCtrl = TextEditingController(text: org.address);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final org = ref.read(settingsProvider).organizationSettings.copyWith(
          schoolName: _nameCtrl.text,
          contactEmail: _emailCtrl.text,
          contactPhone: _phoneCtrl.text,
          address: _addressCtrl.text,
        );
    ref.read(settingsProvider.notifier).saveOrganizationSettings(org);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(settingsProvider);
    final org = state.organizationSettings;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFDB8750).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: const Color(0xFFDB8750).withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xFFDB8750), size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Changes to organization settings affect all users across the platform.',
                  style: TextStyle(fontSize: 13, color: Color(0xFFDB8750)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Organization Identity',
          subtitle: 'Manage school name, logo, and contact details.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2)),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.school,
                            color: theme.primaryColor,
                            size: 32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.upload_outlined, size: 16),
                        label: const Text('Update Logo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.scaffoldBackgroundColor,
                          foregroundColor: theme.textTheme.bodyLarge?.color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                                color:
                                    theme.dividerColor.withValues(alpha: 0.2)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Recommended size: 512x512px',
                          style: TextStyle(
                              fontSize: 11,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.7))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SettingsFormField(label: 'School Name', controller: _nameCtrl),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: SettingsFormField(
                          label: 'Contact Email', controller: _emailCtrl)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: SettingsFormField(
                          label: 'Contact Phone', controller: _phoneCtrl)),
                ],
              ),
              const SizedBox(height: 16),
              SettingsFormField(
                  label: 'Address', controller: _addressCtrl, maxLines: 2),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MayaButton(
                      label: 'Save Identity',
                      onPressed: _save,
                      isLoading: state.isSaving),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Academic Configuration',
          subtitle: 'Manage terms, academic years, and working days.',
          child: Column(
            children: [
              SettingsInfoRow(
                  label: 'Current Academic Year',
                  value: org.currentAcademicYear),
              SettingsInfoRow(label: 'Current Term', value: org.currentTerm),
              const SettingsDivider(),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text('Working Days',
                        style: TextStyle(
                            fontSize: 13,
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.65))),
                  ),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final day in [
                          'Monday',
                          'Tuesday',
                          'Wednesday',
                          'Thursday',
                          'Friday',
                          'Saturday',
                          'Sunday'
                        ])
                          FilterChip(
                            label: Text(day.substring(0, 3)),
                            selected: org.workingDays.contains(day),
                            onSelected: (val) {
                              // Handle working days update in a real app
                            },
                            selectedColor:
                                const Color(0xFFDB8750).withValues(alpha: 0.2),
                            checkmarkColor: const Color(0xFFDB8750),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to academic wizard
                    },
                    icon: const Icon(Icons.edit_calendar_outlined, size: 16),
                    label: const Text('Manage Academic Calendar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDB8750),
                      side: const BorderSide(color: Color(0xFFDB8750)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
