import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/add_student_provider.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class Step2Family extends ConsumerWidget {
  const Step2Family({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addStudentProvider);
    final notifier = ref.read(addStudentProvider.notifier);
    final theme = Theme.of(context);
    final guardians = state.draft.student.guardians;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Who supports this student?',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Add parents, guardians, and emergency contacts.',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.textTheme.bodyMedium?.color)),
        const SizedBox(height: 48),
        if (state.validationErrors.containsKey('guardians'))
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withAlpha(50)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Text(state.validationErrors['guardians']!,
                    style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        if (guardians.isEmpty)
          _buildEmptyState(context, notifier, theme, guardians)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent: 220,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: guardians.length + 1,
            itemBuilder: (context, index) {
              if (index == guardians.length) {
                return _buildAddGuardianCard(
                    context, notifier, theme, guardians);
              }
              return _buildGuardianCard(
                  context, guardians[index], index, notifier, theme, guardians);
            },
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, AddStudentNotifier notifier,
      ThemeData theme, List<Guardian> guardians) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(48),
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
            Icon(Icons.family_restroom, size: 64, color: theme.dividerColor),
            const SizedBox(height: 16),
            Text('No guardians added yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Guardian'),
              onPressed: () => _showGuardianModal(context, notifier, guardians),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddGuardianCard(BuildContext context,
      AddStudentNotifier notifier, ThemeData theme, List<Guardian> guardians) {
    return InkWell(
      onTap: () => _showGuardianModal(context, notifier, guardians),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor.withAlpha(150),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: theme.primaryColor.withAlpha(50),
              width: 2,
              style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 48, color: theme.primaryColor),
            const SizedBox(height: 12),
            Text('Add Guardian',
                style: TextStyle(
                    color: theme.primaryColor, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildGuardianCard(BuildContext context, Guardian g, int index,
      AddStudentNotifier notifier, ThemeData theme, List<Guardian> guardians) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withAlpha(25),
                  child: Text(g.name.isNotEmpty ? g.name[0] : '?',
                      style: const TextStyle(color: AppTheme.primaryColor)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                          '${g.relation} ${g.isPrimary ? '• Primary Guardian' : ''}',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.phone,
                        size: 16, color: theme.textTheme.bodySmall?.color),
                    const SizedBox(width: 8),
                    Text(g.phone, style: theme.textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.email,
                        size: 16, color: theme.textTheme.bodySmall?.color),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(
                            g.email.isEmpty ? 'No email provided' : g.email,
                            style: theme.textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis)),
                  ],
                ),
                if (g.isEmergencyContact) ...[
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.warning, size: 16, color: Colors.redAccent),
                      SizedBox(width: 8),
                      Text('Emergency Contact',
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w500,
                              fontSize: 12)),
                    ],
                  ),
                ]
              ],
            ),
          ),
          const Spacer(),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _showGuardianModal(
                      context, notifier, guardians,
                      guardianToEdit: g, editIndex: index),
                  child: const Text('Edit'),
                ),
                TextButton(
                  onPressed: () {
                    final current = guardians;
                    final updated = List<Guardian>.from(current)
                      ..removeAt(index);
                    notifier.updateStudentField(guardians: updated);
                  },
                  child:
                      const Text('Remove', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showGuardianModal(BuildContext context, AddStudentNotifier notifier,
      List<Guardian> currentGuardians,
      {Guardian? guardianToEdit, int? editIndex}) {
    showDialog(
      context: context,
      builder: (context) => _GuardianDialog(
          notifier: notifier,
          currentGuardians: currentGuardians,
          guardianToEdit: guardianToEdit,
          editIndex: editIndex),
    );
  }
}

class _GuardianDialog extends StatefulWidget {
  final AddStudentNotifier notifier;
  final List<Guardian> currentGuardians;
  final Guardian? guardianToEdit;
  final int? editIndex;

  const _GuardianDialog(
      {required this.notifier,
      required this.currentGuardians,
      this.guardianToEdit,
      this.editIndex});

  @override
  State<_GuardianDialog> createState() => _GuardianDialogState();
}

class _GuardianDialogState extends State<_GuardianDialog> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String relation = 'Mother';
  String phone = '';
  String email = '';
  bool isPrimary = false;
  bool isEmergencyContact = false;

  @override
  void initState() {
    super.initState();
    if (widget.guardianToEdit != null) {
      name = widget.guardianToEdit!.name;
      relation = widget.guardianToEdit!.relation;
      phone = widget.guardianToEdit!.phone;
      email = widget.guardianToEdit!.email;
      isPrimary = widget.guardianToEdit!.isPrimary;
      isEmergencyContact = widget.guardianToEdit!.isEmergencyContact;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.guardianToEdit != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEditing ? 'Edit Guardian' : 'Add Guardian',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextFormField(
                initialValue: name,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  filled: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => name = v!,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue:
                    ['Mother', 'Father', 'Guardian', 'Other'].contains(relation)
                        ? relation
                        : 'Other',
                decoration: InputDecoration(
                  labelText: 'Relationship',
                  filled: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(value: 'Mother', child: Text('Mother')),
                  DropdownMenuItem(value: 'Father', child: Text('Father')),
                  DropdownMenuItem(value: 'Guardian', child: Text('Guardian')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (v) => setState(() => relation = v!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: phone,
                      decoration: InputDecoration(
                        labelText: 'Phone',
                        filled: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                      onSaved: (v) => phone = v!,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: email,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        filled: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                      onSaved: (v) => email = v ?? '',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Permissions & Access',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Primary Guardian'),
                subtitle: const Text('Main point of contact for the school'),
                value: isPrimary,
                onChanged: (v) => setState(() => isPrimary = v),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                title: const Text('Emergency Contact'),
                subtitle: const Text('Can be contacted in emergencies'),
                value: isEmergencyContact,
                onChanged: (v) => setState(() => isEmergencyContact = v),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final g = Guardian(
                          name: name,
                          relation: relation,
                          phone: phone,
                          email: email,
                          isPrimary: isPrimary,
                          isEmergencyContact: isEmergencyContact,
                        );
                        final current = widget.currentGuardians;
                        if (isEditing && widget.editIndex != null) {
                          final updated = List<Guardian>.from(current);
                          updated[widget.editIndex!] = g;
                          widget.notifier
                              .updateStudentField(guardians: updated);
                        } else {
                          widget.notifier
                              .updateStudentField(guardians: [...current, g]);
                        }
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(isEditing ? 'Save Changes' : 'Add Guardian'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
