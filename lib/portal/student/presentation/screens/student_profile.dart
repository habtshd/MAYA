import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/student_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';

import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/overview_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/academic_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/attendance_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/student_discipline_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/student_canteen_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/support_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/health_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/sessions_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/reports_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/documents_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/communication_tab.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/widgets/profile_tabs/timeline_tab.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  final String studentId;
  const StudentProfileScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = [
    'Overview',
    'Academic',
    'Attendance',
    'Behavior & Wellbeing',
    'Support & Inclusion',
    'Health & Medical',
    'Canteen',
    'Sessions',
    'Reports',
    'Documents',
    'Communication',
    'Timeline',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(studentDetailsProvider(widget.studentId));
    final theme = Theme.of(context);

    if (state.isLoading && state.details == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading Student...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(state.error!,
                  style:
                      theme.textTheme.titleLarge?.copyWith(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final details = state.details;
    if (details == null) return const SizedBox();

    final student = details.student;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(student.fullName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.cardColor,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.message), onPressed: () {}),
          IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(160), // Header + TabBar
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                children: [
                  _buildProfileHeader(student, theme),
                  TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabs: _tabs.map((t) => Tab(text: t)).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: TabBarView(
            controller: _tabController,
            children: [
              OverviewTab(details: details),
              AcademicTab(details: details),
              AttendanceTab(details: details),
              StudentDisciplineTab(studentId: student.id),
              SupportTab(details: details),
              HealthTab(details: details),
              StudentCanteenTab(studentId: student.id),
              SessionsTab(details: details),
              ReportsTab(details: details),
              DocumentsTab(details: details),
              CommunicationTab(details: details),
              TimelineTab(details: details),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(Student student, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      color: theme.cardColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppTheme.primaryColor.withAlpha(25),
            backgroundImage: student.avatarUrl.isNotEmpty
                ? NetworkImage(student.avatarUrl)
                : null,
            child: student.avatarUrl.isEmpty
                ? Text(student.initials,
                    style: const TextStyle(
                        fontSize: 28,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold))
                : null,
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(student.fullName,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: student.gpa >= 3.0
                            ? Colors.green.withAlpha(25)
                            : Colors.orange.withAlpha(25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.school,
                              size: 14,
                              color: student.gpa >= 3.0
                                  ? Colors.green
                                  : Colors.orange),
                          const SizedBox(width: 4),
                          Text(
                            'GPA ${student.gpa.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: student.gpa >= 3.0
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'ID: ${student.id} · Grade ${student.grade}${student.section} · ${student.academicYear}',
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: theme.textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 4),
                Text(
                  'Homeroom: ${student.homeroom} · ${student.nationality} · DOB: ${student.dob}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.textTheme.bodySmall?.color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
