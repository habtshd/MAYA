import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/providers/staff_provider.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/leave_model.dart';

class LeaveManagementScreen extends ConsumerWidget {
  const LeaveManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final leaveRequestsAsync = ref.watch(leaveRequestsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Leave Management'),
        backgroundColor: theme.cardColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddLeaveDialog(context, ref),
          )
        ],
      ),
      body: leaveRequestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const Center(child: Text('No leave requests found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index] as LeaveRequestModel;
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(req.staffName,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          _buildStatusChip(req.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${req.type} Leave',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      Text(
                          'From: ${req.startDate.split('T').first} To: ${req.endDate.split('T').first}',
                          style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Text('Reason: ${req.reason}',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey)),
                      if (req.status == 'Pending') ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                ref
                                    .read(leaveRequestsProvider.notifier)
                                    .updateLeaveStatus(
                                        req.id, 'Rejected', 'ADM-001');
                              },
                              child: const Text('Reject',
                                  style: TextStyle(color: Colors.red)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                ref
                                    .read(leaveRequestsProvider.notifier)
                                    .updateLeaveStatus(
                                        req.id, 'Approved', 'ADM-001');
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                              child: const Text('Approve'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Approved':
        color = Colors.green;
        break;
      case 'Rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
        break;
    }
    return Chip(
      label: Text(status),
      backgroundColor: color.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: color, fontSize: 12),
      padding: EdgeInsets.zero,
    );
  }

  void _showAddLeaveDialog(BuildContext context, WidgetRef ref) {
    // Simple stub for adding leave
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Request Leave'),
            content: const Text('Form to request leave would go here.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final newRequest = LeaveRequestModel(
                    id: '',
                    staffId: 'STF-001',
                    staffName: 'John Doe',
                    type: 'Sick',
                    startDate: DateTime.now().toIso8601String(),
                    endDate: DateTime.now()
                        .add(const Duration(days: 2))
                        .toIso8601String(),
                    status: 'Pending',
                    reason: 'Not feeling well',
                    reviewerId: '',
                  );
                  ref
                      .read(leaveRequestsProvider.notifier)
                      .submitLeaveRequest(newRequest);
                  Navigator.pop(context);
                },
                child: const Text('Submit Dummy Request'),
              ),
            ],
          );
        });
  }
}
