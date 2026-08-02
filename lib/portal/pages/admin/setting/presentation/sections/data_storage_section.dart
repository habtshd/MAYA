import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_card.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_form_field.dart';

class DataStorageSection extends StatelessWidget {
  const DataStorageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget buildStorageBar(
        String label, double percentage, Color color, String size) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: color)),
                    const SizedBox(width: 8),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
                Text(size,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage,
              backgroundColor: theme.dividerColor.withValues(alpha: 0.1),
              color: color,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Storage Usage',
          subtitle: 'Review your organization\'s cloud storage allocation.',
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Used: 42.5 GB',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color)),
                  Text('100 GB Available',
                      style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.7))),
                ],
              ),
              const SizedBox(height: 16),
              buildStorageBar('Documents & Files', 0.65,
                  const Color(0xFF3B82F6), '27.6 GB'),
              buildStorageBar(
                  'Media & Images', 0.25, const Color(0xFF10B981), '10.6 GB'),
              buildStorageBar(
                  'Database Backups', 0.10, const Color(0xFFDB8750), '4.3 GB'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Data Management',
          subtitle: 'Export data and manage automated backups.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsInfoRow(
                  label: 'Last Automated Backup',
                  value: 'Today, 03:00 AM',
                  icon: Icons.backup_outlined),
              const SettingsInfoRow(
                  label: 'Backup Retention',
                  value: '30 Days',
                  icon: Icons.history_outlined),
              const SizedBox(height: 16),
              const SettingsDivider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Export Organization Data',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('Download a complete zip file of all records.',
                          style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.7))),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const Text('Export ZIP'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Delete Organization Data',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.red)),
                      const SizedBox(height: 4),
                      Text(
                          'Permanently remove all data. This cannot be undone.',
                          style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.7))),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white),
                    child: const Text('Delete Data'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
