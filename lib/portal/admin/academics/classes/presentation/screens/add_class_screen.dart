import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';
import 'package:maya_flutter/portal/admin/people/teachers/presentation/providers/teacher_provider.dart';
import 'package:maya_flutter/portal/admin/academics/classes/data/models/class_model.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/providers/add_class_provider.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/providers/class_provider.dart';

class AddClassScreen extends ConsumerStatefulWidget {
  const AddClassScreen({super.key});

  @override
  ConsumerState<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends ConsumerState<AddClassScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _capacityController = TextEditingController(text: '30');
  final _roomController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(addClassProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _capacityController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  void _syncControllersWithState(AddClassState state) {
    if (_nameController.text != state.className) {
      _nameController.text = state.className;
    }
    if (_codeController.text != state.classCode && state.classCode.isNotEmpty) {
      _codeController.text = state.classCode;
    } else if (_codeController.text.isEmpty &&
        state.generatedClassCode.isNotEmpty) {
      _codeController.text = state.generatedClassCode;
    }
    if (_capacityController.text != state.capacity.toString()) {
      _capacityController.text = state.capacity.toString();
    }
    if (_roomController.text != state.room) {
      _roomController.text = state.room;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(addClassProvider);
    final notifier = ref.read(addClassProvider.notifier);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    _syncControllersWithState(state);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Create a new class'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            if (state.currentStep > 0) {
              _showDraftDialog();
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              _buildProgressIndicator(state.currentStep, theme),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: theme.dividerColor.withAlpha(20)),
                        ),
                        child: _buildCurrentStep(state, notifier, theme),
                      ),
                    ),
                    if (isDesktop)
                      Expanded(
                        flex: 1,
                        child: _buildLiveSummary(state, theme),
                      ),
                  ],
                ),
              ),
              _buildBottomActions(state, notifier, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(int currentStep, ThemeData theme) {
    final steps = ['Class Identity', 'Structure', 'Team & Subjects', 'Review'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index % 2 != 0) {
            return Expanded(
              child: Container(
                height: 2,
                color: index ~/ 2 < currentStep
                    ? AppTheme.primaryColor
                    : theme.dividerColor.withAlpha(30),
              ),
            );
          }
          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex < currentStep;
          final isActive = stepIndex == currentStep;
          return Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive || isCompleted
                      ? AppTheme.primaryColor
                      : theme.dividerColor.withAlpha(20),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text('${stepIndex + 1}',
                          style: TextStyle(
                            color: isActive
                                ? Colors.white
                                : theme.textTheme.bodyMedium?.color,
                            fontWeight: FontWeight.bold,
                          )),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                steps[stepIndex],
                style: TextStyle(
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive || isCompleted
                      ? theme.textTheme.bodyLarge?.color
                      : Colors.grey,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep(
      AddClassState state, AddClassNotifier notifier, ThemeData theme) {
    switch (state.currentStep) {
      case 0:
        return _buildStep1Identity(state, notifier, theme);
      case 1:
        return _buildStep2Structure(state, notifier, theme);
      case 2:
        return _buildStep3Team(state, notifier, theme);
      case 3:
        return _buildStep4Review(state, notifier, theme);
      default:
        return const SizedBox();
    }
  }

  Widget _buildStep1Identity(
      AddClassState state, AddClassNotifier notifier, ThemeData theme) {
    final academicYearsAsync = ref.watch(academicYearsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Class Identity',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Start by defining the identity of this class.',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
        const SizedBox(height: 32),
        Text('Class Name',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            hintText: 'e.g. Grade 5A',
            border: OutlineInputBorder(),
          ),
          onChanged: (val) {
            notifier.updateClassName(val);
            if (_codeController.text.isEmpty ||
                _codeController.text == state.generatedClassCode) {
              notifier.updateClassCode(state.generatedClassCode);
            }
          },
        ),
        const SizedBox(height: 24),
        Text('Class Code',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: _codeController,
          decoration: InputDecoration(
            hintText: 'Auto-generated code',
            border: const OutlineInputBorder(),
            helperText: state.generatedClassCode.isNotEmpty
                ? 'Automatically generated as ${state.generatedClassCode}'
                : null,
          ),
          onChanged: (val) => notifier.updateClassCode(val),
        ),
        const SizedBox(height: 24),
        Text('Academic Year',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        academicYearsAsync.when(
          data: (years) {
            return DropdownButtonFormField<String>(
              initialValue: state.academicYear.isEmpty && years.isNotEmpty
                  ? null
                  : state.academicYear,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              hint: const Text('Select Academic Year'),
              items: years
                  .map((y) =>
                      DropdownMenuItem(value: y.name, child: Text(y.name)))
                  .toList(),
              onChanged: (val) =>
                  val != null ? notifier.updateAcademicYear(val) : null,
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('Failed to load academic years'),
        ),
      ],
    );
  }

  Widget _buildStep2Structure(
      AddClassState state, AddClassNotifier notifier, ThemeData theme) {
    final curriculaAsync = ref.watch(curriculaProvider);
    final sections = ['Early Years', 'Primary', 'Middle School', 'High School'];

    List<String> gradeOptions = [];
    if (state.section == 'Early Years') {
      gradeOptions = ['FS1', 'FS2', 'Year 1'];
    } else if (state.section == 'Primary') {
      gradeOptions = ['Grade 1', 'Grade 2', 'Grade 3', 'Grade 4', 'Grade 5'];
    } else if (state.section == 'Middle School') {
      gradeOptions = ['Grade 6', 'Grade 7', 'Grade 8'];
    } else if (state.section == 'High School') {
      gradeOptions = ['Grade 9', 'Grade 10', 'Grade 11', 'Grade 12'];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Academic Structure',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Connect the class to the school\'s academic structure.',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
        const SizedBox(height: 32),
        Text('Curriculum',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        curriculaAsync.when(
          data: (curricula) => DropdownButtonFormField<String>(
            initialValue: state.curriculum.isEmpty ? null : state.curriculum,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            hint: const Text('Select Curriculum'),
            items: curricula
                .map(
                    (c) => DropdownMenuItem(value: c.name, child: Text(c.name)))
                .toList(),
            onChanged: (val) =>
                val != null ? notifier.updateCurriculum(val) : null,
          ),
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('Error loading curriculum'),
        ),
        const SizedBox(height: 24),
        Text('Academic Section',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: state.section.isEmpty ? null : state.section,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          hint: const Text('Select Section'),
          items: sections
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (val) => val != null ? notifier.updateSection(val) : null,
        ),
        const SizedBox(height: 24),
        Text('Grade Level',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (state.section.isEmpty)
          const Text('Select an academic section first',
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
        else
          DropdownButtonFormField<String>(
            initialValue: state.gradeLevel.isEmpty ? null : state.gradeLevel,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            hint: const Text('Select Grade'),
            items: gradeOptions
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (val) =>
                val != null ? notifier.updateGradeLevel(val) : null,
          ),
      ],
    );
  }

  Widget _buildStep3Team(
      AddClassState state, AddClassNotifier notifier, ThemeData theme) {
    final teachersAsync = ref.watch(teachersProvider);
    final subjectsAsync = ref.watch(subjectsProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Build the class team',
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Assign teachers and subjects to this class.',
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
          const SizedBox(height: 32),
          Text('Class Teacher',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          teachersAsync.when(
            data: (teachers) => DropdownButtonFormField<String>(
              initialValue: state.primaryTeacherId.isEmpty
                  ? null
                  : state.primaryTeacherId,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              hint: const Text('Select Primary Class Teacher'),
              items: teachers
                  .map((t) =>
                      DropdownMenuItem(value: t.id, child: Text(t.fullName)))
                  .toList(),
              onChanged: (val) =>
                  val != null ? notifier.setPrimaryTeacher(val) : null,
            ),
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const Text('Error loading teachers'),
          ),
          const SizedBox(height: 32),
          Text('Subjects & Subject Teachers',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          subjectsAsync.when(
            data: (subjectsList) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                    hint: const Text('+ Add Subject'),
                    items: subjectsList
                        .map((s) => DropdownMenuItem(
                            value: s.name, child: Text(s.name)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) notifier.addSubject(val);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (state.subjects.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: state.subjects.map((sub) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Expanded(
                                    flex: 1,
                                    child: Text(sub.subjectName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold))),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: teachersAsync.when(
                                    data: (teachers) =>
                                        DropdownButtonFormField<String>(
                                      initialValue: sub.teacherId,
                                      decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8)),
                                      hint: const Text(
                                          'Assign Teacher (Optional)'),
                                      items: teachers
                                          .map((t) => DropdownMenuItem(
                                              value: t.id,
                                              child: Text(t.fullName)))
                                          .toList(),
                                      onChanged: (val) =>
                                          notifier.setSubjectTeacher(
                                              sub.subjectName, val),
                                    ),
                                    loading: () => const SizedBox(),
                                    error: (_, __) => const SizedBox(),
                                  ),
                                ),
                                IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.red),
                                    onPressed: () => notifier
                                        .removeSubject(sub.subjectName)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const Text('Error loading subjects'),
          ),
          const SizedBox(height: 32),
          Text('Class Capacity & Location',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _capacityController,
                  decoration: const InputDecoration(
                      labelText: 'Maximum Capacity',
                      border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  onChanged: (val) =>
                      notifier.updateCapacity(int.tryParse(val) ?? 30),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _roomController,
                  decoration: const InputDecoration(
                      labelText: 'Room / Location (Optional)',
                      border: OutlineInputBorder()),
                  onChanged: (val) => notifier.updateRoom(val),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStep4Review(
      AddClassState state, AddClassNotifier notifier, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Review & Create',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
            'You\'re about to create ${state.className} for the ${state.academicYear} academic year.',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
        const SizedBox(height: 32),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildReviewSection(
                    'Class Identity',
                    [
                      'Name: ${state.className}',
                      'Code: ${state.classCode.isEmpty ? state.generatedClassCode : state.classCode}',
                      'Year: ${state.academicYear}',
                    ],
                    0,
                    notifier,
                    theme),
                const SizedBox(height: 24),
                _buildReviewSection(
                    'Academic Structure',
                    [
                      'Curriculum: ${state.curriculum}',
                      'Section: ${state.section}',
                      'Grade: ${state.gradeLevel}',
                    ],
                    1,
                    notifier,
                    theme),
                const SizedBox(height: 24),
                _buildReviewSection(
                    'Team & Settings',
                    [
                      'Primary Teacher: ${state.primaryTeacherId.isNotEmpty ? "Assigned" : "Not Assigned"}',
                      'Subjects: ${state.subjects.length} assigned',
                      'Capacity: 0 / ${state.capacity} Students',
                      'Room: ${state.room.isEmpty ? "Not Assigned" : state.room}',
                    ],
                    2,
                    notifier,
                    theme),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewSection(String title, List<String> details, int stepIndex,
      AddClassNotifier notifier, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              TextButton(
                onPressed: () => notifier.setStep(stepIndex),
                child: const Text('Edit'),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          ...details.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text('• $d'),
              )),
        ],
      ),
    );
  }

  Widget _buildLiveSummary(AddClassState state, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(top: 24, right: 24, bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live Summary',
              style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          const SizedBox(height: 24),
          _summaryItem(
              'Class', state.className.isEmpty ? '...' : state.className),
          _summaryItem(
              'Code',
              state.classCode.isEmpty
                  ? state.generatedClassCode
                  : state.classCode),
          _summaryItem(
              'Year', state.academicYear.isEmpty ? '...' : state.academicYear),
          _summaryItem(
              'Grade', state.gradeLevel.isEmpty ? '...' : state.gradeLevel),
          _summaryItem('Capacity', '0 / ${state.capacity}'),
          _summaryItem('Subjects', '${state.subjects.length}'),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBottomActions(
      AddClassState state, AddClassNotifier notifier, ThemeData theme) {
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
            onPressed: () {
              if (state.currentStep > 0) {
                notifier.prevStep();
              } else {
                _showDraftDialog();
              }
            },
            child: Text(state.currentStep == 0 ? 'Cancel' : 'Back'),
          ),
          Row(
            children: [
              OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Draft saved successfully.')));
                  context.pop();
                },
                child: const Text('Save Draft'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                onPressed: state.isSubmitting
                    ? null
                    : () async {
                        if (state.currentStep < 3) {
                          notifier.nextStep();
                        } else {
                          _submitClass(state, notifier);
                        }
                      },
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(state.currentStep < 3 ? 'Continue' : 'Create Class'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _submitClass(AddClassState state, AddClassNotifier notifier) async {
    notifier.setSubmitting(true);

    // Simulate validation/duplicate check
    final existingClasses = ref.read(classesProvider).value ?? [];
    bool isDuplicate = existingClasses.any((c) =>
        c.className.toLowerCase() == state.className.toLowerCase() &&
        c.academicYear == state.academicYear);

    if (isDuplicate) {
      notifier.setSubmitting(false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'A class named ${state.className} already exists for ${state.academicYear}.'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    // Assigning teachers structure for model
    List<ClassTeacherInfo> teachersList = [];
    if (state.primaryTeacherId.isNotEmpty) {
      final tList = ref.read(teachersProvider).value ?? [];
      final t = tList.where((x) => x.id == state.primaryTeacherId).firstOrNull;
      if (t != null) {
        teachersList.add(ClassTeacherInfo(
            id: t.id,
            name: t.fullName,
            role: 'Class Teacher',
            avatarUrl: t.avatarUrl));
      }
    }

    // Construct new ClassModel
    final newClass = ClassModel(
      id: 'C-${DateTime.now().millisecondsSinceEpoch}',
      className: state.className,
      classCode:
          state.classCode.isEmpty ? state.generatedClassCode : state.classCode,
      gradeLevel: state.gradeLevel,
      section: state.section,
      academicYear: state.academicYear,
      teachers: teachersList,
      studentCount: 0,
      capacity: state.capacity,
      room: state.room,
      subjects: state.subjects.map((s) => s.subjectName).toList(),
    );

    await ref.read(classesProvider.notifier).addClass(newClass);

    notifier.setSubmitting(false);

    if (mounted) {
      _showSuccessDialog(state);
    }
  }

  void _showSuccessDialog(AddClassState state) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text('Class created successfully'),
                ],
              ),
              content: Text(
                  '${state.className} has been created for the ${state.academicYear} academic year.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop(); // close dialog
                    ref.read(addClassProvider.notifier).reset(); // reset form
                  },
                  child: const Text('Add Another Class'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.pop(); // go back to list
                  },
                  child: const Text('Return to Classes'),
                ),
              ],
            ));
  }

  void _showDraftDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unsaved Changes'),
        content: const Text(
            'Your class setup is incomplete. Save as draft before leaving?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
            child: const Text('Discard', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Draft saved successfully.')));
              context.pop();
            },
            child: const Text('Save Draft'),
          ),
        ],
      ),
    );
  }
}
