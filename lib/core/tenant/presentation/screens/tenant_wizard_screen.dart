import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/models/tenant_role.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/services/organization_service.dart';
import 'package:maya_flutter/core/tenant/services/user_service.dart';

class TenantWizardScreen extends ConsumerStatefulWidget {
  const TenantWizardScreen({super.key});

  @override
  ConsumerState<TenantWizardScreen> createState() => _TenantWizardScreenState();
}

class _TenantWizardScreenState extends ConsumerState<TenantWizardScreen> {
  int _currentStep = 0;

  // Step 1: Info
  final _nameCtrl = TextEditingController(text: 'Horizon International Academy');
  final _addressCtrl = TextEditingController(text: '742 Evergreen Boulevard');
  final _phoneCtrl = TextEditingController(text: '+1 (555) 321-7654');
  final _emailCtrl = TextEditingController(text: 'admissions@horizonacademy.edu');
  final _websiteCtrl = TextEditingController(text: 'https://horizonacademy.edu');
  String _schoolType = 'international_school';
  String _currency = 'USD';
  String _timezone = 'UTC+1';

  // Step 2: Branding
  String _primaryColor = '#4F46E5'; // Indigo
  String _secondaryColor = '#1E1B4B'; // Deep Indigo
  String _accentColor = '#818CF8';
  String _logo = 'assets/images/logo.png';

  // Step 3: Modules
  bool _modStudents = true;
  bool _modTeachers = true;
  bool _modParents = true;
  bool _modClasses = true;
  bool _modAttendance = true;
  bool _modAssignments = true;
  bool _modExams = true;
  bool _modGrades = true;
  bool _modTimetable = true;
  bool _modPayments = true;
  bool _modFinance = true;
  bool _modAnnouncements = true;
  bool _modMessaging = true;
  bool _modNotifications = true;
  bool _modLibrary = true;
  bool _modTransport = true;
  bool _modReports = true;
  bool _modDocuments = true;
  bool _modStaff = true;
  bool _modElearning = true;
  bool _modHostel = false;
  bool _modCanteen = true;
  bool _modLabs = true;
  bool _modAiAssistant = true;

  // Step 4: Admin
  final _adminNameCtrl = TextEditingController(text: 'Dr. Arthur Vance');
  final _adminEmailCtrl = TextEditingController(text: 'principal@horizonacademy.edu');
  final _adminPasswordCtrl = TextEditingController(text: 'admin123');

  bool _isCreating = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _websiteCtrl.dispose();
    _adminNameCtrl.dispose();
    _adminEmailCtrl.dispose();
    _adminPasswordCtrl.dispose();
    super.dispose();
  }

  void _applyColorPreset(String primary, String secondary, String accent) {
    setState(() {
      _primaryColor = primary;
      _secondaryColor = secondary;
      _accentColor = accent;
    });
  }

  Future<void> _deploySchool() async {
    setState(() => _isCreating = true);

    try {
      final features = FeatureConfig(
        students: _modStudents,
        teachers: _modTeachers,
        parents: _modParents,
        classes: _modClasses,
        attendance: _modAttendance,
        assignments: _modAssignments,
        exams: _modExams,
        grades: _modGrades,
        timetable: _modTimetable,
        payments: _modPayments,
        finance: _modFinance,
        announcements: _modAnnouncements,
        messaging: _modMessaging,
        notifications: _modNotifications,
        library: _modLibrary,
        transportation: _modTransport,
        reports: _modReports,
        documents: _modDocuments,
        staff: _modStaff,
        elearning: _modElearning,
        hostel: _modHostel,
        canteen: _modCanteen,
        laboratories: _modLabs,
        aiAssistant: _modAiAssistant,
      );

      final orgService = ref.read(organizationServiceProvider);
      final newOrg = await orgService.createOrganization(
        name: _nameCtrl.text.trim(),
        schoolType: _schoolType,
        logo: _logo,
        primaryColor: _primaryColor,
        secondaryColor: _secondaryColor,
        accentColor: _accentColor,
        address: _addressCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        website: _websiteCtrl.text.trim(),
        timezone: _timezone,
        currency: _currency,
        features: features,
        actorId: 'admin',
        actorName: 'Platform Administrator',
      );

      // Register initial admin user for this school
      final userService = ref.read(userServiceProvider);
      userService.createUser(
        name: _adminNameCtrl.text.trim(),
        email: _adminEmailCtrl.text.trim(),
        role: TenantRole.schoolAdmin,
        organizationId: newOrg.id,
      );

      // Switch context to newly created school
      await ref.read(tenantProvider.notifier).switchTenant(newOrg.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully deployed ${newOrg.name}! Environment generated.'),
            backgroundColor: const Color(0xFF16A34A),
            duration: const Duration(seconds: 4),
          ),
        );
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to deploy school: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Onboard New International School'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/tenants'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Stepper(
            type: StepperType.horizontal,
            currentStep: _currentStep,
            onStepTapped: (step) => setState(() => _currentStep = step),
            onStepContinue: () {
              if (_currentStep < 4) {
                setState(() => _currentStep += 1);
              } else {
                _deploySchool();
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep -= 1);
              } else {
                context.go('/tenants');
              }
            },
            controlsBuilder: (context, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Row(
                  children: [
                    if (_isCreating)
                      const Row(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(width: 16),
                          Text('Generating school environment and isolating data...'),
                        ],
                      )
                    else ...[
                      ElevatedButton(
                        onPressed: details.onStepContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        child: Text(_currentStep == 4 ? 'Deploy & Generate Environment' : 'Next Step'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: Text(_currentStep == 0 ? 'Cancel' : 'Previous'),
                      ),
                    ],
                  ],
                ),
              );
            },
            steps: [
              // 1. Identity
              Step(
                title: const Text('Identity'),
                isActive: _currentStep >= 0,
                state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                content: _buildStepIdentity(theme),
              ),
              // 2. Branding
              Step(
                title: const Text('Branding'),
                isActive: _currentStep >= 1,
                state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                content: _buildStepBranding(theme),
              ),
              // 3. Modules
              Step(
                title: const Text('Modules'),
                isActive: _currentStep >= 2,
                state: _currentStep > 2 ? StepState.complete : StepState.indexed,
                content: _buildStepModules(theme),
              ),
              // 4. Admin
              Step(
                title: const Text('Admin'),
                isActive: _currentStep >= 3,
                state: _currentStep > 3 ? StepState.complete : StepState.indexed,
                content: _buildStepAdmin(theme),
              ),
              // 5. Review & Deploy
              Step(
                title: const Text('Deploy'),
                isActive: _currentStep >= 4,
                state: _currentStep == 4 ? StepState.editing : StepState.indexed,
                content: _buildStepDeploy(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIdentity(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'School Information & Localization',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Configure basic metadata and regional parameters for the new school.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'School Full Name *',
            hintText: 'e.g. Cambridge Global Academy',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _schoolType,
                decoration: const InputDecoration(
                  labelText: 'School Type',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'international_school', child: Text('International School (K-12)')),
                  DropdownMenuItem(value: 'primary_school', child: Text('Primary / Elementary')),
                  DropdownMenuItem(value: 'secondary_school', child: Text('Secondary / High School')),
                  DropdownMenuItem(value: 'academy', child: Text('Preparatory Academy')),
                ],
                onChanged: (v) => setState(() => _schoolType = v!),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _currency,
                decoration: const InputDecoration(
                  labelText: 'Primary Currency',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar (\$)')),
                  DropdownMenuItem(value: 'EUR', child: Text('EUR - Euro (€)')),
                  DropdownMenuItem(value: 'GBP', child: Text('GBP - British Pound (£)')),
                  DropdownMenuItem(value: 'CAD', child: Text('CAD - Canadian Dollar (\$)')),
                  DropdownMenuItem(value: 'AED', child: Text('AED - UAE Dirham')),
                ],
                onChanged: (v) => setState(() => _currency = v!),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _timezone,
                decoration: const InputDecoration(
                  labelText: 'School Timezone',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'UTC+0', child: Text('UTC+0 (London, GMT)')),
                  DropdownMenuItem(value: 'UTC+1', child: Text('UTC+1 (Paris, Berlin, West Africa)')),
                  DropdownMenuItem(value: 'UTC+2', child: Text('UTC+2 (Cairo, Athens, Johannesburg)')),
                  DropdownMenuItem(value: 'UTC+3', child: Text('UTC+3 (Nairobi, Addis Ababa, Riyadh)')),
                  DropdownMenuItem(value: 'UTC+4', child: Text('UTC+4 (Dubai, Gulf)')),
                  DropdownMenuItem(value: 'UTC-5', child: Text('UTC-5 (New York, EST)')),
                  DropdownMenuItem(value: 'UTC-8', child: Text('UTC-8 (Los Angeles, PST)')),
                  DropdownMenuItem(value: 'UTC+8', child: Text('UTC+8 (Singapore, Beijing, Perth)')),
                  DropdownMenuItem(value: 'UTC+9', child: Text('UTC+9 (Tokyo, Seoul)')),
                ],
                onChanged: (v) => setState(() => _timezone = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Contact Email', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Contact Phone', border: OutlineInputBorder()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _addressCtrl,
          decoration: const InputDecoration(labelText: 'Campus Physical Address', border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _buildStepBranding(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Branding & Visual Palette',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Customize the school’s unique primary brand colors and visual styling.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),

        // Presets
        const Text('Curated School Palettes:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: [
            _buildPresetChip('Royal Navy', '#1D4ED8', '#0F172A', '#60A5FA'),
            _buildPresetChip('Emerald Academy', '#15803D', '#14532D', '#4ADE80'),
            _buildPresetChip('Crimson Collegiate', '#B91C1C', '#450A0A', '#F87171'),
            _buildPresetChip('Maya Bronze (Classic)', '#CD7F32', '#1B4332', '#E58D52'),
            _buildPresetChip('Violet Horizon', '#7C3AED', '#312E81', '#C084FC'),
          ],
        ),
        const SizedBox(height: 24),

        TextField(
          decoration: const InputDecoration(
            labelText: 'School Logo Path or URL',
            hintText: 'e.g. assets/images/logo.png',
            border: OutlineInputBorder(),
          ),
          controller: TextEditingController(text: _logo),
          onChanged: (v) => setState(() => _logo = v),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Primary Color (Hex)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    controller: TextEditingController(text: _primaryColor),
                    onChanged: (v) => setState(() => _primaryColor = v),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Secondary Color (Hex)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    controller: TextEditingController(text: _secondaryColor),
                    onChanged: (v) => setState(() => _secondaryColor = v),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Accent Color (Hex)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    controller: TextEditingController(text: _accentColor),
                    onChanged: (v) => setState(() => _accentColor = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Live Preview Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Branding Live Preview', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(_logo, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'School Name',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'INTERNATIONAL SCHOOL PORTAL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      _buildPreviewColorBlock('Primary', _primaryColor),
                      const SizedBox(width: 8),
                      _buildPreviewColorBlock('Secondary', _secondaryColor),
                      const SizedBox(width: 8),
                      _buildPreviewColorBlock('Accent', _accentColor),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPresetChip(String name, String p, String s, String a) {
    final isSelected = _primaryColor == p;
    return ChoiceChip(
      label: Text(name),
      selected: isSelected,
      onSelected: (_) => _applyColorPreset(p, s, a),
    );
  }

  Widget _buildPreviewColorBlock(String label, String hex) {
    Color col = Colors.blue;
    try {
      String clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) clean = 'ff$clean';
      col = Color(int.parse(clean, radix: 16));
    } catch (_) {}

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: col,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStepModules(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Feature & Module Activation',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select which capabilities to enable for this institution. Disabled modules are seamlessly hidden without modifying code.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 4.5,
          children: [
            SwitchListTile(title: const Text('Students & Admissions'), value: _modStudents, onChanged: (v) => setState(() => _modStudents = v)),
            SwitchListTile(title: const Text('Teachers & Faculty'), value: _modTeachers, onChanged: (v) => setState(() => _modTeachers = v)),
            SwitchListTile(title: const Text('Parents Portal'), value: _modParents, onChanged: (v) => setState(() => _modParents = v)),
            SwitchListTile(title: const Text('Classes & Academics'), value: _modClasses, onChanged: (v) => setState(() => _modClasses = v)),
            SwitchListTile(title: const Text('Attendance Tracking'), value: _modAttendance, onChanged: (v) => setState(() => _modAttendance = v)),
            SwitchListTile(title: const Text('Assignments & Homework'), value: _modAssignments, onChanged: (v) => setState(() => _modAssignments = v)),
            SwitchListTile(title: const Text('Exams & Assessments'), value: _modExams, onChanged: (v) => setState(() => _modExams = v)),
            SwitchListTile(title: const Text('Grades & Reports'), value: _modGrades, onChanged: (v) => setState(() => _modGrades = v)),
            SwitchListTile(title: const Text('Timetable & Scheduling'), value: _modTimetable, onChanged: (v) => setState(() => _modTimetable = v)),
            SwitchListTile(title: const Text('Fees & Invoices'), value: _modPayments, onChanged: (v) => setState(() => _modPayments = v)),
            SwitchListTile(title: const Text('Financials & Salaries'), value: _modFinance, onChanged: (v) => setState(() => _modFinance = v)),
            SwitchListTile(title: const Text('Announcements & Bulletin'), value: _modAnnouncements, onChanged: (v) => setState(() => _modAnnouncements = v)),
            SwitchListTile(title: const Text('Internal Messaging'), value: _modMessaging, onChanged: (v) => setState(() => _modMessaging = v)),
            SwitchListTile(title: const Text('Push & Email Notifications'), value: _modNotifications, onChanged: (v) => setState(() => _modNotifications = v)),
            SwitchListTile(title: const Text('Library Management'), value: _modLibrary, onChanged: (v) => setState(() => _modLibrary = v)),
            SwitchListTile(title: const Text('Transportation & Fleet'), value: _modTransport, onChanged: (v) => setState(() => _modTransport = v)),
            SwitchListTile(title: const Text('Reports & Analytics'), value: _modReports, onChanged: (v) => setState(() => _modReports = v)),
            SwitchListTile(title: const Text('Documents & Records'), value: _modDocuments, onChanged: (v) => setState(() => _modDocuments = v)),
            SwitchListTile(title: const Text('Staff & HR Management'), value: _modStaff, onChanged: (v) => setState(() => _modStaff = v)),
            SwitchListTile(title: const Text('E-Learning & Virtual LMS'), value: _modElearning, onChanged: (v) => setState(() => _modElearning = v)),
            SwitchListTile(title: const Text('Hostel / Boarding'), value: _modHostel, onChanged: (v) => setState(() => _modHostel = v)),
            SwitchListTile(title: const Text('Canteen & Meal Plans'), value: _modCanteen, onChanged: (v) => setState(() => _modCanteen = v)),
            SwitchListTile(title: const Text('Science & Computer Labs'), value: _modLabs, onChanged: (v) => setState(() => _modLabs = v)),
            SwitchListTile(title: const Text('MayaAI / AI Assistant'), value: _modAiAssistant, onChanged: (v) => setState(() => _modAiAssistant = v)),
          ],
        ),
      ],
    );
  }

  Widget _buildStepAdmin(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Initial School Administrator Account',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Create the primary institutional administrator who will oversee this school’s portal.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _adminNameCtrl,
          decoration: const InputDecoration(labelText: 'Administrator Name *', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _adminEmailCtrl,
          decoration: const InputDecoration(labelText: 'Administrator Work Email *', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _adminPasswordCtrl,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Temporary Password *', border: OutlineInputBorder()),
        ),
      ],
    );
  }

  Widget _buildStepDeploy(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Review & Deploy School Environment',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Please verify the configuration. Clicking deploy will initialize the school’s isolated workspace.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: theme.primaryColor,
                  child: const Icon(Icons.school, color: Colors.white),
                ),
                title: Text(_nameCtrl.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                subtitle: Text('Type: ${_schoolType.replaceAll('_', ' ')} · Currency: $_currency'),
              ),
              const Divider(height: 24),
              _buildSummaryRow('Contact Email', _emailCtrl.text),
              _buildSummaryRow('Campus Location', _addressCtrl.text),
              _buildSummaryRow('Primary Brand Color', _primaryColor),
              _buildSummaryRow('Initial Administrator', '${_adminNameCtrl.text} (${_adminEmailCtrl.text})'),
              _buildSummaryRow('Boarding / Hostel', _modHostel ? 'Enabled' : 'Disabled'),
              _buildSummaryRow('Transportation', _modTransport ? 'Enabled' : 'Disabled'),
              _buildSummaryRow('Library Module', _modLibrary ? 'Enabled' : 'Disabled'),
              _buildSummaryRow('Data Isolation Level', 'Strict Multi-Tenant (Isolated TenantID)'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
