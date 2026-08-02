import 'package:flutter/material.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/pages/admin/home/data/models/dashboard_model.dart';

class DashboardPulseSections extends StatelessWidget {
  final DashboardData data;

  const DashboardPulseSections({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            // 1. Action Center
            _buildSectionTitle(
                context, 'Action Center', Icons.notifications_active),
            _buildActionCenter(context),

            const SizedBox(height: 24),
            // 2. School Health Snapshot & 3. Academic Pulse
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildSchoolHealth(context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildAcademicPulse(context)),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildSchoolHealth(context),
                    const SizedBox(height: 16),
                    _buildAcademicPulse(context),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            // 4. Student Welfare & 5. Operations
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildStudentWelfare(context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildOperationsPulse(context)),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildStudentWelfare(context),
                    const SizedBox(height: 16),
                    _buildOperationsPulse(context),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            // 6. Finance & 7. Communication
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildFinancePulse(context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildCommunicationPulse(context)),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildFinancePulse(context),
                    const SizedBox(height: 16),
                    _buildCommunicationPulse(context),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            // 8. Maya AI Insights
            _buildSectionTitle(context, 'Maya AI Insights', Icons.auto_awesome),
            _buildMayaAiInsights(context),

            const SizedBox(height: 24),
            // 9. Upcoming School Activity & 10. Module Activity
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildUpcomingActivity(context)),
                      const SizedBox(width: 16),
                      Expanded(flex: 3, child: _buildModuleActivity(context)),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildUpcomingActivity(context),
                    const SizedBox(height: 16),
                    _buildModuleActivity(context),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            // 11. Platform Health
            _buildPlatformHealth(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required BuildContext context, required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildMetric(BuildContext context, String label, String value,
      {Color? color}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // --- 1. Action Center ---
  Widget _buildActionCenter(BuildContext context) {
    if (data.alertsCategorized.critical.isEmpty &&
        data.alertsCategorized.needsAttention.isEmpty) {
      return _buildCard(
        context: context,
        child: const Center(child: Text("No immediate actions required.")),
      );
    }

    return Column(
      children: [
        if (data.alertsCategorized.critical.isNotEmpty)
          ...data.alertsCategorized.critical.map((alert) => _buildActionItem(
              context, alert, Colors.red, Icons.error_outline)),
        if (data.alertsCategorized.needsAttention.isNotEmpty)
          ...data.alertsCategorized.needsAttention.map((alert) =>
              _buildActionItem(
                  context, alert, Colors.orange, Icons.warning_amber_rounded)),
      ],
    );
  }

  Widget _buildActionItem(
      BuildContext context, String text, Color color, IconData icon) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 14, color: color),
        ],
      ),
    );
  }

  // --- 2. School Health Snapshot ---
  Widget _buildSchoolHealth(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              context, 'School Health Snapshot', Icons.favorite_border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(
                  context, 'Health Score', '${data.healthInfo.healthScore}%',
                  color: Colors.green),
              _buildMetric(
                  context, 'Retention', '${data.healthInfo.retentionRate}%'),
              _buildMetric(context, 'Student/Teacher',
                  data.healthInfo.studentTeacherRatio),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(context, 'Capacity',
                  '${data.healthInfo.capacityUtilization}%'),
              _buildMetric(context, 'Satisfaction',
                  '${data.healthInfo.parentSatisfaction}%'),
              const SizedBox(width: 50), // spacer
            ],
          ),
        ],
      ),
    );
  }

  // --- 3. Academic Pulse ---
  Widget _buildAcademicPulse(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, 'Academic Pulse', Icons.school_outlined),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(context, 'Below Expected',
                  '${data.academicIntelligence.studentsBelowExpected}',
                  color: Colors.orange),
              _buildMetric(context, 'Exceeding',
                  '${data.academicIntelligence.studentsExceeding}',
                  color: Colors.green),
              _buildMetric(context, 'Intervention',
                  '${data.academicIntelligence.interventionNeeded}',
                  color: Colors.red),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data.academicIntelligence.alertMessage,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // --- 4. Student Welfare Pulse ---
  Widget _buildStudentWelfare(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              context, 'Student Welfare', Icons.health_and_safety_outlined),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(
                  context, 'Open Cases', '${data.safeguarding.openCases}',
                  color: Colors.red),
              _buildMetric(
                  context, 'Support Plans', '${data.inclusion.supportPlans}'),
              _buildMetric(
                  context, 'Active IEPs', '${data.inclusion.activeIeps}'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data.inclusion.summaryText,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // --- 5. Operations Pulse ---
  Widget _buildOperationsPulse(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              context, 'Operations Pulse', Icons.settings_suggest_outlined),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(context, 'Maintenance',
                  '${data.operationsSummary.openMaintenanceRequests}'),
              _buildMetric(context, 'Avail. Rooms',
                  '${data.operationsSummary.availableClassrooms}'),
              _buildMetric(context, 'Equip. Issues',
                  '${data.operationsSummary.equipmentIssues}'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.directions_bus, size: 16, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  data.operationsSummary.liveBusStatus,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // --- 6. Finance Pulse ---
  Widget _buildFinancePulse(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, 'Finance Pulse', Icons.attach_money),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(context, 'Collected Month',
                  '\$${data.financialOverview.collectedThisMonth.toStringAsFixed(0)}',
                  color: Colors.green),
              _buildMetric(context, 'Pending',
                  '\$${data.financialOverview.pendingPayments.toStringAsFixed(0)}',
                  color: Colors.orange),
              _buildMetric(context, 'Overdue',
                  '\$${data.financialOverview.overduePayments.toStringAsFixed(0)}',
                  color: Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  // --- 7. Communication Pulse ---
  Widget _buildCommunicationPulse(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, 'Communication', Icons.campaign_outlined),
          if (data.announcements.isEmpty)
            const Text("No recent announcements")
          else
            ...data.announcements.take(2).map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.announcement,
                          size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          a.title,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  // --- 8. Maya AI Insights ---
  Widget _buildMayaAiInsights(BuildContext context) {
    if (data.brightAiRecommendations.isEmpty) {
      return _buildCard(
        context: context,
        child: const Text("No insights available right now."),
      );
    }
    return Column(
      children: data.brightAiRecommendations.map((insight) {
        Color iconColor = Colors.blue;
        IconData icon = Icons.lightbulb_outline;
        if (insight.severity == 'critical') {
          iconColor = Colors.red;
          icon = Icons.warning_amber_rounded;
        } else if (insight.severity == 'warning') {
          iconColor = Colors.orange;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: iconColor.withValues(alpha: 0.1),
              child: Icon(icon, color: iconColor),
            ),
            title: Text(insight.query,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(insight.finding, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 4),
                Text("Action: ${insight.recommendedAction}",
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            isThreeLine: true,
          ),
        );
      }).toList(),
    );
  }

  // --- 9. Upcoming Activity ---
  Widget _buildUpcomingActivity(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              context, 'Upcoming Schedule', Icons.calendar_today),
          if (data.scheduleToday.isEmpty)
            const Text("No upcoming schedule items.")
          else
            ...data.scheduleToday.take(4).map((schedule) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        schedule.time,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(schedule.subject,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('${schedule.grade} • ${schedule.room}',
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // --- 10. Module Activity ---
  Widget _buildModuleActivity(BuildContext context) {
    return _buildCard(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, 'System Activity', Icons.history),
          if (data.recentActivity.isEmpty)
            const Text("No recent activity.")
          else
            ...data.recentActivity.take(5).map((activity) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: Colors.grey[400]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activity.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                          if (activity.meta.isNotEmpty)
                            Text(activity.meta,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                    Text(activity.time,
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[500])),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // --- 11. Platform Health ---
  Widget _buildPlatformHealth(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 16),
          SizedBox(width: 8),
          Text(
            "Platform Health: All Systems Operational",
            style: TextStyle(
                color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
