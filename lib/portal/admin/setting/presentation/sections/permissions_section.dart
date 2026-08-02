import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';

class PermissionsSection extends StatelessWidget {
  const PermissionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final modules = [
      'Students',
      'Teachers',
      'Academics',
      'Grades',
      'Payments',
      'System Settings'
    ];
    final roles = ['Admin', 'Teacher', 'Parent'];
    final permissions = {
      'Admin': List.filled(modules.length, true),
      'Teacher': [true, false, true, true, false, false],
      'Parent': [true, false, false, true, true, false],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Role Permissions Matrix',
          subtitle: 'Define module access for each role across the platform.',
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(
                  theme.dividerColor.withValues(alpha: 0.05)),
              columns: [
                const DataColumn(
                    label: Text('MODULE',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey))),
                ...roles.map((r) => DataColumn(
                    label: Text(r.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold)))),
              ],
              rows: modules.asMap().entries.map((entry) {
                final idx = entry.key;
                final mod = entry.value;
                return DataRow(
                  cells: [
                    DataCell(Text(mod,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13))),
                    ...roles.map((r) {
                      final hasPerm = permissions[r]![idx];
                      return DataCell(
                        Center(
                          child: hasPerm
                              ? const Icon(Icons.check_circle,
                                  color: Colors.green, size: 20)
                              : const Icon(Icons.cancel,
                                  color: Colors.grey, size: 20),
                        ),
                      );
                    }),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
