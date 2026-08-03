import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class OverviewTab extends StatelessWidget {
  final StudentDetails details;
  const OverviewTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = details.student;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuickStatsRow(theme, student),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildPersonalInfoCard(theme, student)),
              const SizedBox(width: 24),
              Expanded(flex: 1, child: _buildGuardiansCard(theme, student)),
            ],
          ),
          const SizedBox(height: 24),
          _buildRecentAlertsCard(theme, details),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow(ThemeData theme, Student student) {
    return Row(
      children: [
        Expanded(
            child: _buildStatBox('Attendance', '${student.attendanceRate}%',
                Icons.calendar_today, Colors.blue, theme)),
        const SizedBox(width: 16),
        Expanded(
            child: _buildStatBox('Academic Average', '${student.gpa}/4.0',
                Icons.school, Colors.green, theme)),
        const SizedBox(width: 16),
        Expanded(
            child: _buildStatBox(
                'Support Status',
                student.supportPlan ? 'Active Plan' : 'No Plan',
                Icons.psychology,
                Colors.purple,
                theme)),
        const SizedBox(width: 16),
        Expanded(
            child: _buildStatBox(
                'GPA',
                student.gpa.toStringAsFixed(2),
                Icons.school,
                student.gpa >= 3.0 ? Colors.green : Colors.orange,
                theme)),
      ],
    );
  }

  Widget _buildStatBox(
      String title, String value, IconData icon, Color color, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.textTheme.bodySmall?.color)),
              Text(value,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(ThemeData theme, Student student) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Personal Information',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 32),
          _buildInfoRow('Legal Name', student.fullName, 'Preferred Name',
              student.preferredName, theme),
          const SizedBox(height: 16),
          _buildInfoRow(
              'Date of Birth', student.dob, 'Gender', student.gender, theme),
          const SizedBox(height: 16),
          _buildInfoRow('Nationality', student.nationality, 'Home Language',
              student.languages.join(', '), theme),
          const SizedBox(height: 16),
          _buildInfoRow('Admission Date', student.admissionDate,
              'Previous School', student.previousSchool, theme),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      String l1, String v1, String l2, String v2, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l1, style: theme.textTheme.bodySmall),
              Text(v1.isEmpty ? '-' : v1,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l2, style: theme.textTheme.bodySmall),
              Text(v2.isEmpty ? '-' : v2,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGuardiansCard(ThemeData theme, Student student) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Guardians',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 32),
          if (student.guardians.isEmpty) const Text('No guardians listed.'),
          ...student.guardians.map((g) => Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                        backgroundColor: AppTheme.primaryColor.withAlpha(25),
                        child: const Icon(Icons.person,
                            color: AppTheme.primaryColor)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text('${g.relation} · ${g.phone}',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                        icon: const Icon(Icons.message, size: 20),
                        onPressed: () {}),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildRecentAlertsCard(ThemeData theme, StudentDetails details) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Activity & Alerts',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 32),
          if (details.timeline.isEmpty) const Text('No recent activity.'),
          ...details.timeline.take(3).map((e) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  e.category == 'academic'
                      ? Icons.school
                      : e.category == 'support'
                          ? Icons.psychology
                          : Icons.notifications,
                  color: AppTheme.primaryColor,
                ),
                title: Text(e.title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(e.description),
                trailing: Text(e.date, style: theme.textTheme.bodySmall),
              )),
        ],
      ),
    );
  }
}
