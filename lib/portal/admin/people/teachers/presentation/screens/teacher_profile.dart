import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/admin/people/teachers/presentation/providers/teacher_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/data/models/teacher_model.dart';

class TeacherProfileScreen extends ConsumerStatefulWidget {
  final String teacherId;
  const TeacherProfileScreen({super.key, required this.teacherId});

  @override
  ConsumerState<TeacherProfileScreen> createState() =>
      _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends ConsumerState<TeacherProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = [
    'Overview',
    'Teaching',
    'Schedule',
    'Performance',
    'Development',
    'Leave',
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
    final state = ref.watch(teacherDetailsProvider(widget.teacherId));
    final theme = Theme.of(context);

    if (state.isLoading && state.details == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(state.error!)),
      );
    }

    final details = state.details;
    if (details == null) return const SizedBox();

    final teacher = details.teacher;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(teacher.fullName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/teachers'),
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.message_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(160),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                children: [
                  _buildProfileHeader(teacher, theme),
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
              _buildOverviewTab(details, theme),
              _buildTeachingTab(details, theme),
              _buildScheduleTab(details, theme),
              _buildPerformanceTab(details, theme),
              _buildPDTab(details, theme),
              _buildLeaveTab(details, theme),
              _buildDocumentsTab(details, theme),
              _buildCommunicationTab(details, theme),
              _buildTimelineTab(details, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(Teacher teacher, ThemeData theme) {
    final isAvailable = teacher.availability == 'Available';
    final availColor = isAvailable ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      color: theme.cardColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.primaryColor.withAlpha(25),
            child: Text(teacher.initials,
                style: const TextStyle(
                    fontSize: 24,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(teacher.fullName,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(teacher.jobTitle,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.textTheme.bodySmall?.color)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('ID: ${teacher.id}', style: theme.textTheme.bodySmall),
                    const SizedBox(width: 12),
                    Text('·', style: theme.textTheme.bodySmall),
                    const SizedBox(width: 12),
                    Text(teacher.department, style: theme.textTheme.bodySmall),
                    const SizedBox(width: 12),
                    Text('·', style: theme.textTheme.bodySmall),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: availColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 8, color: availColor),
                          const SizedBox(width: 4),
                          Text(teacher.availability,
                              style: TextStyle(
                                  color: availColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(TeacherDetails details, ThemeData theme) {
    final teacher = details.teacher;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _kpiCard(theme, '${details.assignments.length}', 'Classes',
                  Icons.class_outlined, Colors.blue),
              const SizedBox(width: 16),
              _kpiCard(
                  theme,
                  '${details.assignments.fold(0, (s, a) => s + a.studentCount)}',
                  'Students',
                  Icons.people_outline,
                  Colors.green),
              const SizedBox(width: 16),
              _kpiCard(theme, '${details.performance.attendanceRate}%',
                  'Attendance', Icons.check_circle_outline, Colors.purple),
            ],
          ),
          const SizedBox(height: 24),
          Text('Assigned Classes',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...details.assignments.map((a) => _assignmentCard(a, theme)),
          const SizedBox(height: 24),
          Text('Professional Info',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _infoRow('Employment Type', teacher.employmentStatus, theme),
                  const Divider(height: 24),
                  _infoRow('Date Joined', teacher.dateJoined, theme),
                  const Divider(height: 24),
                  _infoRow('Work Location', teacher.workLocation, theme),
                  const Divider(height: 24),
                  _infoRow('Email', teacher.email, theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(
      ThemeData theme, String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.dividerColor.withAlpha(25)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 8),
              Text(value,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _assignmentCard(TeachingAssignment a, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withAlpha(25)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withAlpha(25),
          child: Text(a.className,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold)),
        ),
        title: Text('${a.grade} · ${a.className}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(a.subject),
        trailing: Text('${a.studentCount} students',
            style: theme.textTheme.bodySmall),
      ),
    );
  }

  Widget _infoRow(String label, String value, ThemeData theme) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  Widget _buildTeachingTab(TeacherDetails details, ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Teaching Assignments',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...details.assignments.map((a) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.dividerColor.withAlpha(25)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.book_outlined,
                            color: AppTheme.primaryColor, size: 20),
                        const SizedBox(width: 8),
                        Text(a.subject,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _chip(a.grade, theme),
                        const SizedBox(width: 8),
                        _chip('Class ${a.className}', theme),
                        const SizedBox(width: 8),
                        _chip('${a.studentCount} students', theme),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Academic Year: ${a.academicYear}',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _chip(String label, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withAlpha(50)),
      ),
      child: Text(label, style: theme.textTheme.bodySmall),
    );
  }

  Widget _buildScheduleTab(TeacherDetails details, ThemeData theme) {
    if (details.schedule.isEmpty) {
      return Center(
          child: Text('No schedule data available.',
              style: theme.textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: details.schedule.length,
      itemBuilder: (context, index) {
        final s = details.schedule[index];
        final color = s.type == 'upcoming'
            ? Colors.blue
            : s.type == 'in_progress'
                ? Colors.green
                : s.type == 'cancelled'
                    ? Colors.red
                    : Colors.grey;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: color.withAlpha(25),
              child: Icon(Icons.schedule, color: color),
            ),
            title: Text('${s.className} · ${s.subject}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${s.day} · ${s.time} · ${s.room}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(s.type.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                      color: color, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPerformanceTab(TeacherDetails details, ThemeData theme) {
    final p = details.performance;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Professional Performance Indicators',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _perfCard(theme, 'Lesson Plan Completion', p.lessonPlanCompletion,
              Colors.blue, Icons.assignment_outlined),
          _perfCard(theme, 'Report Submission', p.reportSubmission,
              Colors.green, Icons.description_outlined),
          _perfCard(theme, 'Attendance Rate', p.attendanceRate, Colors.purple,
              Icons.how_to_reg_outlined),
          const SizedBox(height: 24),
          Text('Last Evaluation',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 16, color: theme.textTheme.bodySmall?.color),
                      const SizedBox(width: 8),
                      Text(p.lastEvaluationDate,
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(p.evaluationSummary, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _perfCard(
      ThemeData theme, String label, int percent, Color color, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(width: 8),
                    Text(label,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('$percent%',
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent / 100,
                backgroundColor: color.withAlpha(25),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPDTab(TeacherDetails details, ThemeData theme) {
    final pdList = details.professionalDevelopment;
    if (pdList.isEmpty) {
      return Center(
          child: Text('No professional development records.',
              style: theme.textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: pdList.length,
      itemBuilder: (context, index) {
        final pd = pdList[index];
        final isCompleted = pd.status == 'completed';
        final color = isCompleted ? Colors.green : Colors.orange;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Icon(
              isCompleted ? Icons.check_circle : Icons.pending_outlined,
              color: color,
              size: 28,
            ),
            title: Text(pd.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(pd.date),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(pd.status.toUpperCase(),
                  style: TextStyle(
                      color: color, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeaveTab(TeacherDetails details, ThemeData theme) {
    final leaves = details.leaveRecords;
    if (leaves.isEmpty) {
      return Center(
          child: Text('No leave records.', style: theme.textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: leaves.length,
      itemBuilder: (context, index) {
        final leave = leaves[index];
        Color statusColor = leave.status == 'approved'
            ? Colors.green
            : leave.status == 'rejected'
                ? Colors.red
                : leave.status == 'completed'
                    ? Colors.grey
                    : Colors.orange;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withAlpha(25),
                  child: Icon(Icons.event_available, color: statusColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(leave.type,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${leave.startDate} → ${leave.endDate}',
                          style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(leave.reason, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(leave.status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDocumentsTab(TeacherDetails details, ThemeData theme) {
    final docs = details.documents;
    if (docs.isEmpty) {
      return Center(
          child:
              Text('No documents uploaded.', style: theme.textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final isVerified = doc.status == 'verified';
        final statusColor = isVerified
            ? Colors.green
            : doc.status == 'expired'
                ? Colors.red
                : Colors.orange;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withAlpha(25),
              child: const Icon(Icons.description, color: Colors.blue),
            ),
            title: Text(doc.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
                '${doc.type} · Uploaded: ${doc.uploadDate}${doc.expirationDate != null ? ' · Expires: ${doc.expirationDate}' : ''}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(doc.status.toUpperCase(),
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommunicationTab(TeacherDetails details, ThemeData theme) {
    final comms = details.communications;
    if (comms.isEmpty) {
      return Center(
          child: Text('No communications found.',
              style: theme.textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: comms.length,
      itemBuilder: (context, index) {
        final comm = comms[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: Colors.indigo.withAlpha(25),
              child: const Icon(Icons.email, color: Colors.indigo),
            ),
            title: Text(comm.subject,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('From: ${comm.sender} · ${comm.date}'),
            trailing: comm.isRead
                ? null
                : const Icon(Icons.circle, color: Colors.blue, size: 10),
          ),
        );
      },
    );
  }

  Widget _buildTimelineTab(TeacherDetails details, ThemeData theme) {
    final events = details.timeline;
    if (events.isEmpty) {
      return Center(
          child: Text('No timeline events.', style: theme.textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(32),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        final isLast = index == events.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.school,
                        color: AppTheme.primaryColor, size: 18),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: theme.dividerColor.withAlpha(50),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 28.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.date,
                          style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(event.title,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(event.description,
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
