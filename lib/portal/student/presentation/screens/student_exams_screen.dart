import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/student/data/models/student_exam_model.dart';
import 'package:maya_flutter/portal/student/presentation/providers/student_exams_provider.dart';

class StudentExamsScreen extends ConsumerWidget {
  const StudentExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final examsState = ref.watch(studentExamsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('My Exams'),
          backgroundColor: theme.cardColor,
          elevation: 0,
          bottom: TabBar(
            labelColor: const Color(0xFFDB8750),
            unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            indicatorColor: const Color(0xFFDB8750),
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: examsState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: theme.colorScheme.error))),
          data: (exams) {
            final upcoming = exams.where((e) => e.status == ExamStatus.upcoming).toList();
            final completed = exams.where((e) => e.status == ExamStatus.completed).toList();
            
            // Sort upcoming exams by date
            upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));
            // Sort completed exams by date descending
            completed.sort((a, b) => b.dateTime.compareTo(a.dateTime));

            return TabBarView(
              children: [
                _buildExamsList(context, theme, upcoming, isEmpty: upcoming.isEmpty, isUpcoming: true),
                _buildExamsList(context, theme, completed, isEmpty: completed.isEmpty, isUpcoming: false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildExamsList(BuildContext context, ThemeData theme, List<StudentExamModel> exams, {required bool isEmpty, required bool isUpcoming}) {
    if (isEmpty) {
      return Center(
        child: Text(
          isUpcoming ? 'No upcoming exams scheduled.' : 'No completed exams.',
          style: TextStyle(
            fontSize: 16,
            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: exams.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _buildExamCard(theme, exams[index], isFirst: index == 0 && isUpcoming);
      },
    );
  }

  Widget _buildExamCard(ThemeData theme, StudentExamModel exam, {required bool isFirst}) {
    final dateFormat = DateFormat('EEEE, MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');
    
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isFirst ? Border.all(color: exam.themeColor.withValues(alpha: 0.5), width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with Subject and Time
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: exam.themeColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  exam.subject,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: exam.themeColor,
                    fontSize: 14,
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: exam.themeColor),
                    const SizedBox(width: 6),
                    Text(
                      '${timeFormat.format(exam.dateTime)} (${exam.durationMinutes} mins)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: exam.themeColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Body with details
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Date Badge
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('MMM').format(exam.dateTime).toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                        ),
                      ),
                      Text(
                        DateFormat('d').format(exam.dateTime),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.examTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.room, size: 16, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                          const SizedBox(width: 6),
                          Text(
                            exam.room,
                            style: TextStyle(
                              fontSize: 14,
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                          const SizedBox(width: 6),
                          Text(
                            dateFormat.format(exam.dateTime),
                            style: TextStyle(
                              fontSize: 14,
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isFirst)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDB8750).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFDB8750).withValues(alpha: 0.3)),
                    ),
                    child: const Text(
                      'NEXT UP',
                      style: TextStyle(
                        color: Color(0xFFDB8750),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
