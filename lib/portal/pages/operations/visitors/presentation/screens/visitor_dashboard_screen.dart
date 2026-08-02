import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/pages/operations/visitors/presentation/providers/visitor_provider.dart';

class VisitorDashboardScreen extends ConsumerWidget {
  const VisitorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final visitorsAsync = ref.watch(visitorsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Visitor Management Kiosk'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: visitorsAsync.when(
        data: (visitors) {
          final activeVisitors =
              visitors.where((v) => v.status == 'Active').toList();
          final historyVisitors =
              visitors.where((v) => v.status == 'CheckedOut').toList();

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
                        'Active Visitors',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.go('/visitors/check-in');
                        },
                        icon: const Icon(Icons.how_to_reg),
                        label: const Text('New Check-In'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (activeVisitors.isEmpty)
                    Card(
                      elevation: 0,
                      color: Colors.green.withValues(alpha: 0.1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                            child: Text('No active visitors on campus.',
                                style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold))),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 400,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.5,
                      ),
                      itemCount: activeVisitors.length,
                      itemBuilder: (context, index) {
                        return _buildVisitorCard(
                            context, ref, activeVisitors[index], theme,
                            isActive: true);
                      },
                    ),
                  const SizedBox(height: 48),
                  Text('Visitor History',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (historyVisitors.isEmpty)
                    const Text('No historical visitor data.')
                  else
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: historyVisitors.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          return _buildVisitorListTile(
                              historyVisitors[index], theme);
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading visitors: $e')),
      ),
    );
  }

  Widget _buildVisitorCard(
      BuildContext context, WidgetRef ref, visitor, ThemeData theme,
      {required bool isActive}) {
    final timeFormat = DateFormat('h:mm a');
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: AppTheme.primaryColor.withValues(alpha: 0.3), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    visitor.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text('Purpose: ${visitor.purpose}',
                style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('Host: ${visitor.hostName}',
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text('In: ${timeFormat.format(visitor.checkInTime)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 16),
            if (isActive)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(visitorActionProvider.notifier).checkOut(visitor);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    foregroundColor: Colors.red,
                    elevation: 0,
                  ),
                  child: const Text('Check Out'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitorListTile(visitor, ThemeData theme) {
    final timeFormat = DateFormat('MMM d, h:mm a');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: Colors.grey.shade200,
        child: const Icon(Icons.history, color: Colors.grey),
      ),
      title: Text(visitor.name,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text('${visitor.purpose} (Host: ${visitor.hostName})'),
          const SizedBox(height: 4),
          Text(
            'In: ${timeFormat.format(visitor.checkInTime)}  |  Out: ${visitor.checkOutTime != null ? timeFormat.format(visitor.checkOutTime) : "Unknown"}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
