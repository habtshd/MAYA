import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/widgets/maya_button.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_form_field.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_branding_logo.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_selector_badge.dart';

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
    final tenant = ref.read(tenantProvider);
    _nameCtrl = TextEditingController(text: tenant.name);
    _emailCtrl = TextEditingController(text: tenant.email);
    _phoneCtrl = TextEditingController(text: tenant.phone);
    _addressCtrl = TextEditingController(text: tenant.address);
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

    final currentTenant = ref.read(tenantProvider);
    final updatedTenant = currentTenant.copyWith(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      address: _addressCtrl.text,
    );
    ref.read(tenantProvider.notifier).updateTenant(updatedTenant);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(settingsProvider);
    final tenant = ref.watch(tenantProvider);
    final theme = Theme.of(context);
    final primary = tenant.branding.primaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Active Institution Banner with Switcher
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primary.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              TenantBrandingLogo(tenant: tenant, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuring ${tenant.name}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Changes made here apply to this institution and its isolated multi-tenant data.',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              const TenantSelectorBadge(compact: true),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Organization Identity
        SettingsCard(
          title: 'Organization Identity',
          subtitle: 'Manage school name, logo, and campus contact details.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TenantBrandingLogo(tenant: tenant, size: 64),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          // Change Logo dialog or URL prompt
                          _showLogoDialog(context);
                        },
                        icon: const Icon(Icons.upload_outlined, size: 16),
                        label: const Text('Update Logo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.scaffoldBackgroundColor,
                          foregroundColor: theme.textTheme.bodyLarge?.color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                                color: theme.dividerColor.withValues(alpha: 0.2)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Recommended size: 512x512px PNG/SVG',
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
                  label: 'Campus Physical Address', controller: _addressCtrl, maxLines: 2),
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

        // Modular Portals & Capabilities Configuration Card
        SettingsCard(
          title: 'Portals & Capabilities Activation',
          subtitle: 'Enable or disable complete portals and subsystem access for ${tenant.name}.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Academic & People Portals
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Academic & People Portals', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
              ),
              SwitchListTile(
                title: const Text('Student Portal & Admissions', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Student dashboard, enrolled subjects, homework, personal gradebook'),
                value: tenant.features.students,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(students: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Teacher & Faculty Portal', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Faculty dashboard, class rosters, attendance roll-call, grading sheets'),
                value: tenant.features.teachers,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(teachers: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Parents Portal', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Guardian access to student attendance, report cards, school notices'),
                value: tenant.features.parents,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(parents: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Attendance Tracking', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Daily and period-by-period pupil attendance logs and anomaly reports'),
                value: tenant.features.attendance,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(attendance: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Assignments & Homework', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Curriculum assignments, online submissions, and teacher feedback'),
                value: tenant.features.assignments,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(assignments: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Exams & Assessments', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Term exam scheduling, hall tickets, rubric scoring'),
                value: tenant.features.exams,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(exams: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Timetable & Master Schedules', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Classroom periods, room allocations, teacher schedules'),
                value: tenant.features.timetable,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(timetable: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),

              // Financial Operations
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Financial & Billing Portals', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
              ),
              SwitchListTile(
                title: const Text('Fees, Invoices & Online Payments', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Tuition invoicing, digital payment receipts, overdue balances'),
                value: tenant.features.payments,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(payments: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Institutional Accounting & Payroll', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Staff salaries, expense ledgers, institutional budgets'),
                value: tenant.features.finance,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(finance: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),

              // Campus Auxiliary & Facilities
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Campus Services & Facilities', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
              ),
              SwitchListTile(
                title: const Text('Transportation & Bus Fleets', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Driver rosters, bus routes, student pick-up points'),
                value: tenant.features.transportation,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(transportation: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Library & Circulation', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Book catalog, inventory, lending management'),
                value: tenant.features.library,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(library: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Hostels & Student Residences', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Dormitory bed allocation and boarding supervision'),
                value: tenant.features.hostel,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(hostel: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Canteen & Meal Plans', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Daily dining menus, meal passes, dietary tracking'),
                value: tenant.features.canteen,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(canteen: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Science & Computer Laboratories', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Equipment bookings, lab workstation scheduling'),
                value: tenant.features.laboratories,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(laboratories: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),

              // Intelligence & Comms
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('AI Assistant & Communications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
              ),
              SwitchListTile(
                title: const Text('Institutional AI Assistant (MayaAI)', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Cognitive workspace assistant for staff, teachers, and pupils'),
                value: tenant.features.aiAssistant,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(aiAssistant: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Campus Announcements & Bulletins', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Official notices, circulars, and community broadcasts'),
                value: tenant.features.announcements,
                onChanged: (val) {
                  final updated = tenant.features.copyWith(announcements: val);
                  ref.read(tenantProvider.notifier).updateFeatures(updated);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Platform Tenancy Panel Card
        SettingsCard(
          title: 'Platform Tenancy Management',
          subtitle: 'Multi-school administration and onboarding.',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Multi-Tenant Platform Hub',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Manage all school tenants, inspect audit logs, and onboard new schools.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => context.go('/tenants'),
                icon: const Icon(Icons.domain, size: 16),
                label: const Text('Open School Platform'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLogoDialog(BuildContext context) {
    final urlCtrl = TextEditingController(text: ref.read(tenantProvider).branding.logo);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Update School Logo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter asset path or image URL:'),
              const SizedBox(height: 12),
              TextField(
                controller: urlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Logo URL or Asset Path',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final updated = ref.read(tenantProvider).copyWith(
                  branding: ref.read(tenantProvider).branding.copyWith(
                    logo: urlCtrl.text.trim(),
                  ),
                );
                ref.read(tenantProvider.notifier).updateTenant(updated);
                Navigator.of(ctx).pop();
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }
}
