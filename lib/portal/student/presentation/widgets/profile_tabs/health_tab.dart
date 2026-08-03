import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';

class HealthTab extends StatelessWidget {
  final StudentDetails details;
  const HealthTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medical = details.medical;
    final alerts = details.medicalAlerts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (alerts.isNotEmpty) ...[
            Text('Medical Alerts',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...alerts.map((alert) => _buildAlertCard(alert, theme)),
            const SizedBox(height: 32),
          ],
          Text('General Health Information',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Blood Type', medical.bloodType, theme),
                  const Divider(height: 32),
                  _buildInfoRow(
                      'Allergies',
                      medical.allergies.isNotEmpty
                          ? medical.allergies.join(', ')
                          : 'None reported',
                      theme),
                  const Divider(height: 32),
                  _buildInfoRow(
                      'Conditions',
                      medical.conditions.isNotEmpty
                          ? medical.conditions.join(', ')
                          : 'None reported',
                      theme),
                  const Divider(height: 32),
                  _buildInfoRow(
                      'Notes',
                      medical.notes.isNotEmpty
                          ? medical.notes
                          : 'No additional notes',
                      theme),
                  const Divider(height: 32),
                  _buildInfoRow(
                      'Doctor Contact',
                      medical.doctorContact.isNotEmpty
                          ? medical.doctorContact
                          : 'Not provided',
                      theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(MedicalAlert alert, ThemeData theme) {
    final isHigh = alert.severity.toLowerCase() == 'high';
    final isMedium = alert.severity.toLowerCase() == 'medium';
    final color =
        isHigh ? Colors.red : (isMedium ? Colors.orange : Colors.blue);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: color.withAlpha(10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withAlpha(50)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: color, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(alert.condition,
                          style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold, color: color)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: color.withAlpha(25),
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(alert.severity.toUpperCase(),
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: color)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(alert.instructions, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.textTheme.bodySmall?.color)),
        ),
        Expanded(
          child: Text(value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
