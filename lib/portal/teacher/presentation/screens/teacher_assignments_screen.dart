import 'package:flutter/material.dart';

class TeacherAssignmentsScreen extends StatelessWidget {
  const TeacherAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final assignments = [
      {
        'title': 'Chapter 5 Algebra Quiz',
        'class': 'Grade 10 Math',
        'submitted': 28,
        'total': 30,
        'dueDate': 'Today',
        'status': 'Needs Grading',
      },
      {
        'title': 'Projectile Motion Lab Report',
        'class': 'Grade 11 Physics',
        'submitted': 25,
        'total': 25,
        'dueDate': 'Yesterday',
        'status': 'Needs Grading',
      },
      {
        'title': 'Data Structures Project',
        'class': 'Grade 12 CS',
        'submitted': 20,
        'total': 20,
        'dueDate': 'Last Week',
        'status': 'Graded',
      },
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Manage Assignments'),
          backgroundColor: theme.cardColor,
          elevation: 0,
          bottom: TabBar(
            labelColor: const Color(0xFFDB8750),
            unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            indicatorColor: const Color(0xFFDB8750),
            tabs: const [
              Tab(text: 'Needs Grading'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAssignmentList(theme, assignments.where((a) => a['status'] == 'Needs Grading').toList()),
            _buildAssignmentList(theme, assignments.where((a) => a['status'] == 'Graded').toList()),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          backgroundColor: const Color(0xFFDB8750),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAssignmentList(ThemeData theme, List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No assignments here.',
          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = items[index];
        final isGraded = item['status'] == 'Graded';

        return Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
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
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isGraded ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isGraded ? Icons.check_circle : Icons.pending_actions,
                  color: isGraded ? Colors.green : Colors.orange,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['class'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.group, size: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          '${item['submitted']}/${item['total']} Submitted',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.calendar_today, size: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          'Due: ${item['dueDate']}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: isGraded ? Colors.grey[200] : const Color(0xFFDB8750),
                  foregroundColor: isGraded ? Colors.grey[800] : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(isGraded ? 'View' : 'Grade'),
              ),
            ],
          ),
        );
      },
    );
  }
}
