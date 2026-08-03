import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_assignment_model.dart';
import 'package:maya_flutter/portal/student/presentation/providers/student_assignments_provider.dart';

class StudentAssignmentsScreen extends ConsumerWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final assignmentsState = ref.watch(studentAssignmentsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('My Assessments'),
          backgroundColor: theme.cardColor,
          elevation: 0,
          bottom: TabBar(
            labelColor: const Color(0xFFDB8750),
            unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            indicatorColor: const Color(0xFFDB8750),
            tabs: const [
              Tab(text: 'Assignments'),
              Tab(text: 'Homework'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {},
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: assignmentsState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: theme.colorScheme.error))),
          data: (assignments) {
            final assignmentList = assignments.where((a) => a.type == AssignmentType.assignment).toList();
            final homeworkList = assignments.where((a) => a.type == AssignmentType.homework).toList();

            return TabBarView(
              children: [
                _buildAssignmentsList(context, theme, assignmentList, emptyMessage: 'No assignments!'),
                _buildAssignmentsList(context, theme, homeworkList, emptyMessage: 'No homework.'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAssignmentsList(BuildContext context, ThemeData theme, List<StudentAssignmentModel> assignments, {required String emptyMessage}) {
    if (assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in_outlined, size: 64, color: theme.dividerColor.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: 16,
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: assignments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _buildAssignmentCard(theme, assignments[index]);
      },
    );
  }

  Widget _buildAssignmentCard(ThemeData theme, StudentAssignmentModel assignment) {
    final isOverdue = assignment.status == AssignmentStatus.overdue;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: isOverdue ? Border.all(color: Colors.red.withValues(alpha: 0.5), width: 1.5) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: assignment.themeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(Icons.assignment_outlined, color: assignment.themeColor, size: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      assignment.subject,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: assignment.themeColor,
                      ),
                    ),
                    if (isOverdue)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'OVERDUE',
                          style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      )
                    else if (assignment.status == AssignmentStatus.graded)
                      Text(
                        'Score: ${assignment.score}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      )
                    else if (assignment.status == AssignmentStatus.submitted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'SUBMITTED',
                            style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  assignment.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: isOverdue ? Colors.red : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                    const SizedBox(width: 6),
                    Text(
                      'Due: ${assignment.dueDate}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isOverdue ? Colors.red : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (assignment.status == AssignmentStatus.pending || assignment.status == AssignmentStatus.overdue) ...[
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDB8750),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Submit'),
            ),
          ]
        ],
      ),
    );
  }
}
