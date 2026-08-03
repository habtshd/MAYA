import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/data/models/assignment_model.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/providers/assignments_provider.dart';

class CreateAssignmentScreen extends ConsumerStatefulWidget {
  const CreateAssignmentScreen({super.key});

  @override
  ConsumerState<CreateAssignmentScreen> createState() =>
      _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState
    extends ConsumerState<CreateAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  String _subject = 'Mathematics';
  String _assignedTo = 'Grade 10';
  String _priority = 'Medium';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Create Assignment'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Text('Basic Details',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                        labelText: 'Assignment Title',
                        border: OutlineInputBorder()),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Title is required'
                        : null,
                    onSaved: (val) => _title = val ?? '',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                        labelText: 'Instructions',
                        border: OutlineInputBorder()),
                    maxLines: 4,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Instructions are required'
                        : null,
                    onSaved: (val) => _description = val ?? '',
                  ),
                  const SizedBox(height: 32),
                  Text('Settings',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Subject',
                              border: OutlineInputBorder()),
                          initialValue: _subject,
                          items: [
                            'Mathematics',
                            'Science',
                            'History',
                            'English'
                          ]
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) => setState(() => _subject = val!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Assign To',
                              border: OutlineInputBorder()),
                          initialValue: _assignedTo,
                          items: [
                            'Grade 9',
                            'Grade 10',
                            'Grade 11',
                            'Grade 12',
                            'Group B'
                          ]
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _assignedTo = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Priority',
                              border: OutlineInputBorder()),
                          initialValue: _priority,
                          items: ['High', 'Medium', 'Low']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) => setState(() => _priority = val!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                                context: context,
                                initialDate: _dueDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)));
                            if (date != null) setState(() => _dueDate = date);
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                                labelText: 'Due Date',
                                border: OutlineInputBorder()),
                            child: Text(
                                '${_dueDate.month}/${_dueDate.day}/${_dueDate.year}'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                          onPressed: () => context.pop(),
                          child: const Text('Cancel')),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            final newAssignment = Assignment(
                              id: 'A${DateTime.now().millisecondsSinceEpoch}',
                              title: _title,
                              description: _description,
                              subject: _subject,
                              assignedTo: _assignedTo,
                              createdDate: DateTime.now(),
                              dueDate: _dueDate,
                              priority: _priority,
                              status: 'Assigned',
                              totalSubmissionsExpected:
                                  30, // Mock value based on class size
                              submissionsReceived: 0,
                            );
                            ref
                                .read(assignmentsProvider.notifier)
                                .createAssignment(newAssignment);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Assignment Created!')));
                            context.pop();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 16),
                        ),
                        child: const Text('Publish Assignment'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
