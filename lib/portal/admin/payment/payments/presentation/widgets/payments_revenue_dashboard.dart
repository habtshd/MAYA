import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/providers/payments_provider.dart';

class PaymentsRevenueDashboard extends ConsumerWidget {
  const PaymentsRevenueDashboard({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentsProvider);
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');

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
            'Total Revenue',
            currencyFormat.format(summary.totalRevenue),
            Icons.account_balance,
            Colors.blueGrey),
        const SizedBox(width: 16),
        _buildMetricCard(
            context,
            'Collected',
            currencyFormat.format(summary.totalPaid),
            Icons.check_circle_outline,
            Colors.teal),
        const SizedBox(width: 16),
        _buildMetricCard(
            context,
            'Outstanding',
            currencyFormat.format(summary.totalPending + summary.totalOverdue),
            Icons.schedule,
            Colors.deepOrange),
      ],
    );

    final chartsRow = [
      Expanded(
        flex: 2,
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
              Text('Revenue Trend',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: analytics.revenueTrends
                            .asMap()
                            .entries
                            .map(
                                (e) => FlSpot(e.key.toDouble(), e.value.amount))
                            .toList(),
                        isCurved: true,
                        color: Colors.blueGrey,
                        barWidth: 3,
                        belowBarData: BarAreaData(
                            show: true, color: Colors.blueGrey.withAlpha(20)),
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 &&
                                value.toInt() <
                                    analytics.revenueTrends.length) {
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                child: Text(
                                    analytics
                                        .revenueTrends[value.toInt()].period,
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
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            if (value == meta.min || value == meta.max) {
                              return const SizedBox();
                            }
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(
                                  '\$${(value / 1000).toStringAsFixed(0)}k',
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
              width: 800,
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
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: Theme.of(context).dividerColor.withAlpha(25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const Spacer(),
                const Icon(Icons.show_chart, color: Colors.grey, size: 20),
              ],
            ),
            const SizedBox(height: 24),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
