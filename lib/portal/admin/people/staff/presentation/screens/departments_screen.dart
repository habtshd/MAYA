import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/providers/staff_provider.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/department_model.dart';

class DepartmentsScreen extends ConsumerWidget {
  const DepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final departmentsAsync = ref.watch(departmentsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Departments'),
        backgroundColor: theme.cardColor,
      ),
      body: departmentsAsync.when(
        data: (departments) {
          if (departments.isEmpty) {
            return const Center(child: Text('No departments found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: departments.length,
            itemBuilder: (context, index) {
              final dept = departments[index] as DepartmentModel;
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(dept.name,
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          Chip(
                            label: Text('${dept.employeeCount} Employees'),
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.1),
                            labelStyle:
                                const TextStyle(color: AppTheme.primaryColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(dept.description,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.person,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                              'Head of Department: ${dept.headOfDepartmentName}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
