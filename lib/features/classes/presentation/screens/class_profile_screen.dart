import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/class_provider.dart';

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
            Text('This is a placeholder for the full class profile system.',
                style:
                    theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
