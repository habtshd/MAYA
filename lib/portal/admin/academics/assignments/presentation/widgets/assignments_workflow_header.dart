import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/providers/assignments_provider.dart';

class AssignmentsWorkflowHeader extends ConsumerWidget {
  const AssignmentsWorkflowHeader({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notifier = ref.read(assignmentsProvider.notifier);

    final content = [
      Expanded(
        flex: isMobile ? 0 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Assignments Workflow',
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Manage student work progression and deadlines',
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
      if (isMobile) const SizedBox(height: 24),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
        children: [
          Container(
            width: isMobile ? double.infinity : 250,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: TextField(
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: Colors.grey),
                hintText: 'Search assignments...',
                border: InputBorder.none,
              ),
              onChanged: notifier.setSearchQuery,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => context.push('/assignments/create'),
            icon: const Icon(Icons.add_task),
            label: const Text('Create Assignment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ],
      ),
    ];

    if (isMobile) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: content);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: content);
  }
}
