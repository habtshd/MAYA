import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/providers/grades_provider.dart';

class GradesAnalyticsDashboard extends ConsumerWidget {
  const GradesAnalyticsDashboard({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gradesProvider);
    final theme = Theme.of(context);

    if (state.summary == null || state.analytics == null) {
      return const SizedBox(
          height: 200, child: Center(child: CircularProgressIndicator()));
    }

    final summary = state.summary!;
    final analytics = state.analytics!;

    final topMetricsRow = Row(
      children: [
        _buildMetricCard(
            context,
            'Average Grade',
            '${summary.averageGrade.toStringAsFixed(1)}%',
            Icons.grade,
            Colors.blue),
        const SizedBox(width: 16),
        _buildMetricCard(
            context,
            'Highest Grade',
            '${summary.highestGrade.toStringAsFixed(1)}%',
            Icons.keyboard_double_arrow_up,
            Colors.green),
        const SizedBox(width: 16),
        _buildMetricCard(
            context,
            'Lowest Grade',
            '${summary.lowestGrade.toStringAsFixed(1)}%',
            Icons.keyboard_double_arrow_down,
            Colors.orange),
        const SizedBox(width: 16),
        _buildMetricCard(
            context,
            'Pending Assessments',
            summary.pendingAssessments.toString(),
            Icons.pending_actions,
            Colors.red),
      ],
    );

    final chartsRow = [
      Expanded(
        flex: 1,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Grade Distribution',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: analytics.gradeDistribution
                            .fold<int>(
                                0, (max, e) => max > e.count ? max : e.count)
                            .toDouble() *
                        1.2,
                    barGroups:
                        analytics.gradeDistribution.asMap().entries.map((e) {
                      return BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: e.value.count.toDouble(),
                            color: Colors.blue,
                            width: 24,
                            borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4)),
                          ),
                        ],
                      );
                    }).toList(),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 &&
                                value.toInt() <
                                    analytics.gradeDistribution.length) {
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                child: Text(
                                    analytics.gradeDistribution[value.toInt()]
                                        .gradeLabel,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      if (!isMobile) const SizedBox(width: 24),
      if (isMobile) const SizedBox(height: 24),
      Expanded(
        flex: 1,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Academic Trend',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: analytics.averageTrend
                            .asMap()
                            .entries
                            .map((e) =>
                                FlSpot(e.key.toDouble(), e.value.average))
                            .toList(),
                        isCurved: true,
                        color: Colors.purple,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                      ),
                    ],
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 &&
                                value.toInt() < analytics.averageTrend.length) {
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                child: Text(
                                    analytics
                                        .averageTrend[value.toInt()].period,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(value.toInt().toString(),
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 10)),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                            color: theme.dividerColor.withAlpha(20),
                            strokeWidth: 1)),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    return Column(
      children: [
        if (isMobile)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 800, // force width for scroll
              child: topMetricsRow,
            ),
          )
        else
          topMetricsRow,
        const SizedBox(height: 24),
        if (isMobile) Column(children: chartsRow) else Row(children: chartsRow),
      ],
    );
  }

  Widget _buildMetricCard(BuildContext context, String label, String value,
      IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: Theme.of(context).dividerColor.withAlpha(25)),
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
                Icon(icon, color: color, size: 24),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: color.withAlpha(20),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text('Overall',
                      style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
