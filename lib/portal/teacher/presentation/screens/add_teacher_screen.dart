import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class AddTeacherScreen extends ConsumerStatefulWidget {
  const AddTeacherScreen({super.key});

  @override
  ConsumerState<AddTeacherScreen> createState() => _AddTeacherScreenState();
}

class _AddTeacherScreenState extends ConsumerState<AddTeacherScreen> {
  int _currentStep = 0;

  // Step 1 - Personal
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Step 2 - Professional
  final _jobTitleController = TextEditingController();
  String _selectedDepartment = 'Mathematics';
  String _employmentType = 'Full-time';
  final _dateJoinedController = TextEditingController();

  // Step 3 - Assignment
  final List<String> _selectedSubjects = [];
  final List<String> _selectedGrades = [];

  final _departments = [
    'Mathematics',
    'Science',
    'English',
    'History',
    'Physical Education',
    'Arts',
    'Languages'
  ];
  final _grades = [
    'Grade 1',
    'Grade 2',
    'Grade 3',
    'Grade 4',
    'Grade 5',
    'Grade 6',
    'Grade 7',
    'Grade 8',
    'Grade 9',
    'Grade 10',
    'Grade 11',
    'Grade 12'
  ];
  final _subjects = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'English Language',
    'Literature',
    'History',
    'Geography',
    'Art',
    'Music',
    'PE'
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _jobTitleController.dispose();
    _dateJoinedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Add Teacher',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/teachers'),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(theme),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _buildCurrentStep(theme),
            ),
          ),
          _buildNavButtons(theme),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(ThemeData theme) {
    final steps = [
      'Personal',
      'Professional',
      'Assignment',
      'Documents',
      'Review'
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      color: theme.cardColor,
      child: Row(
        children: steps.asMap().entries.map((entry) {
          final i = entry.key;
          final label = entry.value;
          final isActive = i == _currentStep;
          final isDone = i < _currentStep;
          final color =
              isActive || isDone ? AppTheme.primaryColor : theme.dividerColor;

          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isActive || isDone
                            ? AppTheme.primaryColor
                            : theme.cardColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2),
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 14)
                            : Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isActive
                                        ? Colors.white
                                        : theme.textTheme.bodySmall?.color)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(label,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                isActive ? FontWeight.bold : FontWeight.normal,
                            color: isActive
                                ? AppTheme.primaryColor
                                : theme.textTheme.bodySmall?.color)),
                  ],
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 20),
                      color: isDone
                          ? AppTheme.primaryColor
                          : theme.dividerColor.withAlpha(50),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCurrentStep(ThemeData theme) {
    switch (_currentStep) {
      case 0:
        return _buildPersonalStep(theme);
      case 1:
        return _buildProfessionalStep(theme);
      case 2:
        return _buildAssignmentStep(theme);
      case 3:
        return _buildDocumentsStep(theme);
      case 4:
        return _buildReviewStep(theme);
      default:
        return const SizedBox();
    }
  }

  Widget _buildPersonalStep(ThemeData theme) {
    return SingleChildScrollView(
      key: const ValueKey('step0'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Personal Information',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Basic details about the teacher.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.textTheme.bodySmall?.color)),
          const SizedBox(height: 32),
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.primaryColor.withAlpha(25),
                  child: Icon(Icons.person,
                      size: 48, color: AppTheme.primaryColor.withAlpha(128)),
                ),
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppTheme.primaryColor,
                    child:
                        Icon(Icons.camera_alt, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                  child: _textField('First Name', _firstNameController, theme)),
              const SizedBox(width: 16),
              Expanded(
                  child: _textField('Last Name', _lastNameController, theme)),
            ],
          ),
          const SizedBox(height: 16),
          _textField('Email Address', _emailController, theme,
              keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          _textField('Phone Number', _phoneController, theme,
              keyboardType: TextInputType.phone),
        ],
      ),
    );
  }

  Widget _buildProfessionalStep(ThemeData theme) {
    return SingleChildScrollView(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Professional Information',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Role, department, and employment details.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.textTheme.bodySmall?.color)),
          const SizedBox(height: 32),
          _textField('Job Title', _jobTitleController, theme),
          const SizedBox(height: 16),
          _dropdownField('Department', _selectedDepartment, _departments,
              (val) => setState(() => _selectedDepartment = val!), theme),
          const SizedBox(height: 16),
          _dropdownField(
              'Employment Type',
              _employmentType,
              ['Full-time', 'Part-time', 'Contract'],
              (val) => setState(() => _employmentType = val!),
              theme),
          const SizedBox(height: 16),
          _textField('Date Joined', _dateJoinedController, theme,
              hint: 'YYYY-MM-DD'),
        ],
      ),
    );
  }

  Widget _buildAssignmentStep(ThemeData theme) {
    return SingleChildScrollView(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Teaching Assignment',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Assign subjects and grade levels.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.textTheme.bodySmall?.color)),
          const SizedBox(height: 32),
          Text('Subjects',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _subjects.map((s) {
              final selected = _selectedSubjects.contains(s);
              return FilterChip(
                label: Text(s),
                selected: selected,
                selectedColor: AppTheme.primaryColor.withAlpha(40),
                checkmarkColor: AppTheme.primaryColor,
                onSelected: (val) => setState(() {
                  if (val) {
                    _selectedSubjects.add(s);
                  } else {
                    _selectedSubjects.remove(s);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Grade Levels',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _grades.map((g) {
              final selected = _selectedGrades.contains(g);
              return FilterChip(
                label: Text(g),
                selected: selected,
                selectedColor: AppTheme.primaryColor.withAlpha(40),
                checkmarkColor: AppTheme.primaryColor,
                onSelected: (val) => setState(() {
                  if (val) {
                    _selectedGrades.add(g);
                  } else {
                    _selectedGrades.remove(g);
                  }
                }),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsStep(ThemeData theme) {
    return SingleChildScrollView(
      key: const ValueKey('step3'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Documents',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Upload required documents.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.textTheme.bodySmall?.color)),
          const SizedBox(height: 32),
          ...[
            'Teaching License',
            'National ID / Passport',
            'Qualifications / Degrees',
            'Employment Contract'
          ].map((docType) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: theme.dividerColor.withAlpha(50)),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.withAlpha(25),
                    child: const Icon(Icons.upload_file, color: Colors.blue),
                  ),
                  title: Text(docType,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Tap to upload'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {},
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildReviewStep(ThemeData theme) {
    return SingleChildScrollView(
      key: const ValueKey('step4'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Review & Confirm',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Please review the details before creating the teacher profile.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.textTheme.bodySmall?.color)),
          const SizedBox(height: 32),
          _reviewSection(
              'Personal',
              [
                (
                  'Name',
                  '${_firstNameController.text} ${_lastNameController.text}'
                ),
                ('Email', _emailController.text),
                ('Phone', _phoneController.text),
              ],
              theme),
          _reviewSection(
              'Professional',
              [
                ('Job Title', _jobTitleController.text),
                ('Department', _selectedDepartment),
                ('Employment', _employmentType),
                ('Date Joined', _dateJoinedController.text),
              ],
              theme),
          _reviewSection(
              'Assignment',
              [
                (
                  'Subjects',
                  _selectedSubjects.isEmpty
                      ? 'None selected'
                      : _selectedSubjects.join(', ')
                ),
                (
                  'Grades',
                  _selectedGrades.isEmpty
                      ? 'None selected'
                      : _selectedGrades.join(', ')
                ),
              ],
              theme),
        ],
      ),
    );
  }

  Widget _reviewSection(
      String title, List<(String, String)> items, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      SizedBox(
                          width: 120,
                          child:
                              Text(item.$1, style: theme.textTheme.bodySmall)),
                      Expanded(
                          child: Text(item.$2.isEmpty ? '—' : item.$2,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w500))),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButtons(ThemeData theme) {
    final isLast = _currentStep == 4;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border:
            Border(top: BorderSide(color: theme.dividerColor.withAlpha(25))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            OutlinedButton(
              onPressed: () => setState(() => _currentStep--),
              child: const Text('Back'),
            )
          else
            const SizedBox(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: () {
              if (isLast) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Teacher profile created successfully!')),
                );
                context.go('/teachers');
              } else {
                setState(() => _currentStep++);
              }
            },
            child: Text(isLast ? 'Create Teacher' : 'Continue'),
          ),
        ],
      ),
    );
  }

  Widget _textField(
      String label, TextEditingController controller, ThemeData theme,
      {TextInputType? keyboardType, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint ?? 'Enter $label',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _dropdownField(String label, String value, List<String> options,
      ValueChanged<String?> onChanged, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
