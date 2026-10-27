import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/providers/academics_provider.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';

class AcademicsPerformanceTab extends ConsumerWidget {
  const AcademicsPerformanceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenant = ref.watch(tenantProvider);
    final theme = Theme.of(context);
    final performanceAsync = ref.watch(performanceProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Academic Performance Insights',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export Report'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          performanceAsync.when(
            data: (performance) {
              if (performance.isEmpty) {
                return const Text(
                    'No performance data available for this term.');
              }
              return _buildPerformanceTable(performance, theme);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading performance data: $e'),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withAlpha(10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryColor.withAlpha(30)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TenantAiLogo(
                  logoPath: tenant.branding.logo,
                  primaryColor: tenant.branding.primaryColor,
                  accentColor: tenant.branding.accentColor,
                  size: 64,
                  showBadge: true,
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${tenant.name} AI Analysis',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: tenant.branding.primaryColor)),
                      const SizedBox(height: 12),
                      const Text(
                          '• Grade 5 Mathematics shows an 8% improvement from the previous term.\n• General Science in Grade 7 is declining; 4 students require academic intervention.\n• Assessment completion rate across Middle School is at 98%.',
                          style: TextStyle(height: 1.6, fontSize: 15)),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: const Text('Ask MayaAI a question'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPerformanceTable(performance, ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1000),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              columns: const [
                DataColumn(
                    label: Text('Subject',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Grade',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Class',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Average Score',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Assessed',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Completion',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Trend',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('')),
              ],
              rows: performance.map<DataRow>((p) {
                Color trendColor = Colors.grey;
                IconData trendIcon = Icons.horizontal_rule;
                if (p.trend == 'Improving') {
                  trendColor = Colors.green;
                  trendIcon = Icons.trending_up;
                } else if (p.trend == 'Declining') {
                  trendColor = Colors.red;
                  trendIcon = Icons.trending_down;
                }

                return DataRow(
                  cells: [
                    DataCell(Text(p.subjectName,
                        style: const TextStyle(fontWeight: FontWeight.bold))),
                    DataCell(Text(p.gradeLevel)),
                    DataCell(Text(p.className)),
                    DataCell(Text('${p.averageScore}%',
                        style: const TextStyle(fontWeight: FontWeight.bold))),
                    DataCell(
                        Text('${p.studentsAssessed} / ${p.totalStudents}')),
                    DataCell(Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: p.completionRate / 100,
                            backgroundColor: theme.dividerColor.withAlpha(30),
                            valueColor: const AlwaysStoppedAnimation(
                                AppTheme.primaryColor),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${p.completionRate}%',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    )),
                    DataCell(Row(
                      children: [
                        Icon(trendIcon, color: trendColor, size: 16),
                        const SizedBox(width: 4),
                        Text(p.trend,
                            style: TextStyle(
                                color: trendColor,
                                fontWeight: FontWeight.bold)),
                      ],
                    )),
                    DataCell(TextButton(
                        onPressed: () {}, child: const Text('Details'))),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
