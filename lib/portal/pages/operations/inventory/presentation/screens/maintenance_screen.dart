import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/pages/operations/inventory/presentation/providers/inventory_provider.dart';
import 'package:maya_flutter/portal/pages/operations/inventory/data/models/maintenance_model.dart';

class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  static const _statusColors = {
    'Scheduled': Colors.blue,
    'In Progress': Colors.orange,
    'Completed': Colors.green,
    'Cancelled': Colors.red,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final maintenanceAsync = ref.watch(maintenanceProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Maintenance',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.cardColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddMaintenanceDialog(context, ref),
            tooltip: 'Log Maintenance',
          ),
        ],
      ),
      body: maintenanceAsync.when(
        data: (records) {
          if (records.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.build_outlined,
                      size: 64, color: theme.dividerColor),
                  const SizedBox(height: 16),
                  Text('No maintenance records',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Log a maintenance task using the + button above.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: records.length,
            itemBuilder: (context, index) => _buildCard(records[index], theme),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildCard(MaintenanceModel record, ThemeData theme) {
    final statusColor = _statusColors[record.status] ?? Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(record.assetName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Chip(
                  label: Text(record.status),
                  backgroundColor: statusColor.withValues(alpha: 0.1),
                  labelStyle: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${record.type} · Asset ID: ${record.assetId}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Scheduled: ${record.scheduledDate}',
                    style: theme.textTheme.bodySmall),
                if (record.completedDate != null) ...[
                  const SizedBox(width: 16),
                  const Icon(Icons.check_circle_outline,
                      size: 14, color: Colors.green),
                  const SizedBox(width: 6),
                  Text('Completed: ${record.completedDate}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.green)),
                ],
              ],
            ),
            if (record.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(record.notes,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.grey[600])),
            ],
            if (record.cost > 0) ...[
              const SizedBox(height: 8),
              Text('Cost: \$${record.cost.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddMaintenanceDialog(BuildContext context, WidgetRef ref) {
    final assetCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '0');
    String type = 'Routine';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Log Maintenance'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: assetCtrl,
                    decoration: const InputDecoration(labelText: 'Asset Name')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: ['Routine', 'Repair', 'Inspection']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) => setState(() => type = val!),
                ),
                const SizedBox(height: 12),
                TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'Notes'),
                    maxLines: 2),
                const SizedBox(height: 12),
                TextField(
                    controller: costCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Estimated Cost (\$)')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final record = MaintenanceModel(
                  id: '',
                  assetId: 'AST-NEW',
                  assetName: assetCtrl.text,
                  type: type,
                  status: 'Scheduled',
                  scheduledDate: DateTime.now()
                      .add(const Duration(days: 7))
                      .toIso8601String()
                      .split('T')
                      .first,
                  notes: notesCtrl.text,
                  cost: double.tryParse(costCtrl.text) ?? 0,
                );
                await ref.read(maintenanceProvider.notifier).addRecord(record);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
