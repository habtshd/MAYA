import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/data/models/assignment_model.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/providers/assignments_provider.dart';

class AssignmentsWorkflowBoard extends ConsumerWidget {
  const AssignmentsWorkflowBoard({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(assignmentsProvider);
    final assignments =
        ref.read(assignmentsProvider.notifier).filteredAssignments;

    if (state.isLoading && assignments.isEmpty) {
      return const SizedBox(
          height: 300, child: Center(child: CircularProgressIndicator()));
    }

    final columns = [
      _buildColumn(context, 'Draft',
          assignments.where((a) => a.status == 'Draft').toList(), Colors.grey),
      _buildColumn(
          context,
          'Assigned',
          assignments
              .where((a) => a.status == 'Assigned' || a.status == 'Active')
              .toList(),
          Colors.blue),
      _buildColumn(
          context,
          'In Progress',
          assignments.where((a) => a.status == 'In Progress').toList(),
          Colors.orange),
      _buildColumn(
          context,
          'Submitted',
          assignments.where((a) => a.status == 'Submitted').toList(),
          Colors.purple),
      _buildColumn(
          context,
          'Completed',
          assignments.where((a) => a.status == 'Completed').toList(),
          Colors.green),
      _buildColumn(context, 'Overdue',
          assignments.where((a) => a.status == 'Overdue').toList(), Colors.red),
    ];

    if (isMobile) {
      return Column(
        children: columns
            .map((col) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: col,
                ))
            .toList(),
      );
    }

    return SizedBox(
      height: 800,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: columns
              .map((col) => Container(
                    width: 320,
                    margin: const EdgeInsets.only(right: 24),
                    child: col,
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildColumn(BuildContext context, String title,
      List<Assignment> items, Color accentColor) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor.withAlpha(120),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.circle, size: 12, color: accentColor),
                  const SizedBox(width: 8),
                  Text(title.toUpperCase(),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.dividerColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${items.length}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('No assignments',
                    style: TextStyle(
                        color: Colors.grey.withAlpha(150), fontSize: 12)),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final assignment = items[index];
                return _buildAssignmentCard(context, assignment, accentColor);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAssignmentCard(
      BuildContext context, Assignment assignment, Color accentColor) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => context.push('/assignments/${assignment.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withAlpha(25)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: 4,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: accentColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(assignment.subject,
                      style: TextStyle(
                          color: accentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
                if (assignment.priority == 'High')
                  const Icon(Icons.flag, color: Colors.red, size: 16),
              ],
            ),
            const SizedBox(height: 12),
            Text(assignment.title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text('To: ${assignment.assignedTo}',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM d').format(assignment.dueDate),
                      style: TextStyle(
                          color: assignment.dueDate.isBefore(DateTime.now()) &&
                                  assignment.status != 'Completed'
                              ? Colors.red
                              : Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.file_upload_outlined,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                        '${assignment.submissionsReceived}/${assignment.totalSubmissionsExpected}',
                        style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: assignment.totalSubmissionsExpected > 0
                  ? (assignment.submissionsReceived /
                      assignment.totalSubmissionsExpected)
                  : 0,
              backgroundColor: theme.dividerColor.withAlpha(25),
              color: accentColor,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
        ),
      ),
    );
  }
}
