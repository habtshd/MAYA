import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';

class BehaviorTab extends StatelessWidget {
  final StudentDetails details;
  const BehaviorTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final incidents = details.behaviorIncidents;

    if (incidents.isEmpty) {
      return Center(
          child: Text('No behavior incidents recorded.',
              style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: incidents.length,
      itemBuilder: (context, index) {
        final incident = incidents[index];
        final isPositive = incident.type.toLowerCase() == 'positive';
        final isNegative = incident.type.toLowerCase() == 'negative';

        Color iconColor = isPositive
            ? Colors.green
            : (isNegative ? Colors.red : Colors.orange);
        IconData icon = isPositive
            ? Icons.thumb_up
            : (isNegative ? Icons.warning : Icons.info);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: iconColor.withAlpha(25),
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            incident.type.toUpperCase(),
                            style: TextStyle(
                              color: iconColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            incident.date,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        incident.description,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.person,
                              size: 14,
                              color: theme.textTheme.bodySmall?.color),
                          const SizedBox(width: 4),
                          Text(
                            'Reported by ${incident.reportedBy}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
