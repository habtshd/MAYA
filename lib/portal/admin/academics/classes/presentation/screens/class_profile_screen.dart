import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/providers/class_provider.dart';

class ClassProfileScreen extends ConsumerWidget {
  final String classId;

  const ClassProfileScreen({super.key, required this.classId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final classesAsync = ref.watch(classesProvider);
    final classes = classesAsync.value ?? [];

    // In case it's loading or not found
    final classModel = classes.where((c) => c.id == classId).firstOrNull;

    if (classModel == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('${classModel.className} Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/classes'),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.class_, size: 64, color: AppTheme.primaryColor),
            const SizedBox(height: 16),
            Text('Class Profile: ${classModel.className}',
                style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
                'Grade: ${classModel.gradeLevel} | Section: ${classModel.section}',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.blue),
                    title: const Text('Homeroom Teacher'),
                    subtitle: Text(classModel.teachers.isNotEmpty
                        ? classModel.teachers.first.name
                        : 'Not Assigned'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.people, color: Colors.green),
                    title: const Text('Total Enrolled Students'),
                    subtitle: Text('${classModel.studentCount} Students'),
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                        const Icon(Icons.meeting_room, color: Colors.orange),
                    title: const Text('Room Assignment'),
                    subtitle: Text(classModel.room),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
