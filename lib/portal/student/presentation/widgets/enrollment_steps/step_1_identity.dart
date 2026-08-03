import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/add_student_provider.dart';

class Step1Identity extends ConsumerStatefulWidget {
  const Step1Identity({super.key});

  @override
  ConsumerState<Step1Identity> createState() => _Step1IdentityState();
}

class _Step1IdentityState extends ConsumerState<Step1Identity> {
  bool _isInternational = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addStudentProvider);
    final notifier = ref.read(addStudentProvider.notifier);
    final s = state.draft.student;
    final errors = state.validationErrors;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tell us about the student',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Start with the student\'s basic identity information.',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.textTheme.bodyMedium?.color)),
        const SizedBox(height: 48),

        // Photo Upload Card
        Center(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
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
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: theme.primaryColor.withAlpha(25),
                  child: Icon(Icons.person_outline,
                      size: 48, color: theme.primaryColor),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload Photo'),
                  onPressed: () {}, // Simulated
                  style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 48),

        Text('Basic Information',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                initialValue: s.firstName,
                decoration: InputDecoration(
                  labelText: 'First Name',
                  errorText: errors['firstName'],
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                onChanged: (v) => notifier.updateStudentField(firstName: v),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: s.lastName,
                decoration: InputDecoration(
                  labelText: 'Last Name',
                  errorText: errors['lastName'],
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                onChanged: (v) => notifier.updateStudentField(lastName: v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                initialValue: s.preferredName,
                decoration: InputDecoration(
                  labelText: 'Preferred Name (Optional)',
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                onChanged: (v) => notifier.updateStudentField(preferredName: v),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: s.dob,
                decoration: InputDecoration(
                  labelText: 'Date of Birth (YYYY-MM-DD)',
                  errorText: errors['dob'],
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                onChanged: (v) => notifier.updateStudentField(dob: v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: s.gender.isEmpty ? null : s.gender,
          decoration: InputDecoration(
            labelText: 'Gender',
            errorText: errors['gender'],
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
          ),
          items: const [
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
            DropdownMenuItem(
                value: 'Prefer not to say', child: Text('Prefer not to say')),
          ],
          onChanged: (v) => notifier.updateStudentField(gender: v),
        ),

        const SizedBox(height: 48),
        Text('Background',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: s.nationality.isEmpty ? null : s.nationality,
                decoration: InputDecoration(
                  labelText: 'Nationality',
                  errorText: errors['nationality'],
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Ethiopian', child: Text('Ethiopian')),
                  DropdownMenuItem(value: 'Kenyan', child: Text('Kenyan')),
                  DropdownMenuItem(value: 'American', child: Text('American')),
                  DropdownMenuItem(value: 'British', child: Text('British')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (v) {
                  notifier.updateStudentField(nationality: v);
                  setState(() => _isInternational = v != 'Ethiopian');
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: s.homeLanguage,
                decoration: InputDecoration(
                  labelText: 'Home Language',
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                onChanged: (v) => notifier.updateStudentField(homeLanguage: v),
              ),
            ),
          ],
        ),

        // Progressive Disclosure
        if (_isInternational) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.primaryColor.withAlpha(10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.primaryColor.withAlpha(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.public, color: theme.primaryColor),
                    const SizedBox(width: 8),
                    Text('International Student Details',
                        style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: s.previousSchool,
                  decoration: InputDecoration(
                    labelText: 'Previous International School',
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                  onChanged: (v) =>
                      notifier.updateStudentField(previousSchool: v),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Requires language support (ESL)?'),
                  value: s.languages.contains('ESL'),
                  onChanged: (v) {
                    final langs = List<String>.from(s.languages);
                    if (v && !langs.contains('ESL')) langs.add('ESL');
                    if (!v) langs.remove('ESL');
                    notifier.updateStudentField(languages: langs);
                  },
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: theme.primaryColor,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
