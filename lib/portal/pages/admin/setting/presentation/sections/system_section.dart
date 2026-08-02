import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/pages/admin/setting/data/repositories/settings_repository.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_card.dart';

class SystemSection extends StatelessWidget {
  const SystemSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = SettingsRepository(null as dynamic); // mock data

    Widget buildStatusTile(String label, String value, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 8),
              Text(value,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'System Status',
          subtitle: 'Current health and metrics of the Maya platform.',
          child: Column(
            children: [
              Row(
                children: [
                  buildStatusTile(
                      'API LATENCY', '42ms', const Color(0xFF10B981)),
                  const SizedBox(width: 16),
                  buildStatusTile('UPTIME', '99.99%', const Color(0xFF3B82F6)),
                  const SizedBox(width: 16),
                  buildStatusTile(
                      'DATABASE', 'Healthy', const Color(0xFF10B981)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.1))),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    SizedBox(width: 12),
                    Text('All systems operational. No ongoing maintenance.',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'System Audit Log',
          subtitle: 'Recent administrative actions across the platform.',
          padding: EdgeInsets.zero,
          trailing: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download_outlined, size: 16),
            label: const Text('Export CSV'),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: repo.getAuditLogs().length,
            separatorBuilder: (context, index) => const SettingsDivider(),
            itemBuilder: (context, index) {
              final log = repo.getAuditLogs()[index];
              final color = log.severity == 'success'
                  ? Colors.green
                  : log.severity == 'warning'
                      ? const Color(0xFFDB8750)
                      : const Color(0xFF3B82F6);
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(shape: BoxShape.circle, color: color)),
                title: Row(
                  children: [
                    Text(log.actor,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 8),
                    Text(log.action, style: const TextStyle(fontSize: 13)),
                  ],
                ),
                subtitle: Text('${log.target} • ${log.time}',
                    style: TextStyle(
                        fontSize: 11,
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.7))),
              );
            },
          ),
        ),
      ],
    );
  }
}
