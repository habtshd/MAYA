import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/service/discipline/presentation/providers/discipline_provider.dart';

class DisciplineDashboardScreen extends ConsumerWidget {
  const DisciplineDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final recordsAsync = ref.watch(allDisciplineRecordsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Disciplinary & Behavior Tracking'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: recordsAsync.when(
        data: (records) {
          final sortedRecords = List.of(records)
            ..sort((a, b) => b.date.compareTo(a.date));
          final recentRecords = sortedRecords.take(10).toList();

          // Calculate some stats
          final meritsCount = records.where((r) => r.type == 'Merit').length;
          final demeritsCount =
              records.where((r) => r.type == 'Demerit').length;
          final infractionsCount =
              records.where((r) => r.type == 'Infraction').length;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Behavior Overview',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Open add behavior record dialog
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Log Incident / Merit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildStatCard('Merits Awarded', meritsCount.toString(),
                          Colors.green, Icons.star, theme),
                      const SizedBox(width: 16),
                      _buildStatCard(
                          'Demerits Issued',
                          demeritsCount.toString(),
                          Colors.orange,
                          Icons.warning,
                          theme),
                      const SizedBox(width: 16),
                      _buildStatCard(
                          'Major Infractions',
                          infractionsCount.toString(),
                          Colors.red,
                          Icons.gavel,
                          theme),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Recent Records',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (recentRecords.isEmpty)
                    const Center(child: Text('No recent records found.'))
                  else
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentRecords.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final record = recentRecords[index];
                          final isMerit = record.type == 'Merit';
                          final isInfraction = record.type == 'Infraction';

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: isMerit
                                  ? Colors.green.shade100
                                  : isInfraction
                                      ? Colors.red.shade100
                                      : Colors.orange.shade100,
                              child: Icon(
                                isMerit
                                    ? Icons.thumb_up
                                    : isInfraction
                                        ? Icons.error
                                        : Icons.warning,
                                color: isMerit
                                    ? Colors.green
                                    : isInfraction
                                        ? Colors.red
                                        : Colors.orange,
                              ),
                            ),
                            title: Text(
                                'Student: ${record.studentId} - ${record.type}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(record.description),
                                const SizedBox(height: 4),
                                Text(
                                  'By ${record.reportedBy} on ${DateFormat('MMM d, yyyy').format(record.date)}',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${record.points > 0 ? '+' : ''}${record.points}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: record.points > 0
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(record.status,
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: record.status == 'Active'
                                            ? Colors.red
                                            : Colors.green)),
                              ],
                            ),
                            onTap: () {
                              // Link to student profile discipline tab
                              context.go('/students/${record.studentId}');
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading records: $e')),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, Color color, IconData icon, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E7EB),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: displayTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: displayIconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.titleLarge?.color ?? (isDark ? Colors.white : const Color(0xFF111827)),
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
