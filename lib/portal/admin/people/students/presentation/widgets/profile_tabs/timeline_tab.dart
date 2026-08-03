import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class TimelineTab extends StatelessWidget {
  final StudentDetails details;
  const TimelineTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = details.timeline;

    if (events.isEmpty) {
      return Center(
          child: Text('No timeline events found.',
              style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(32),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        final isLast = index == events.length - 1;

        Color categoryColor = Colors.grey;
        IconData categoryIcon = Icons.circle;

        switch (event.category.toLowerCase()) {
          case 'admin':
            categoryColor = Colors.blue;
            categoryIcon = Icons.admin_panel_settings;
            break;
          case 'academic':
            categoryColor = Colors.green;
            categoryIcon = Icons.school;
            break;
          case 'support':
            categoryColor = Colors.purple;
            categoryIcon = Icons.psychology;
            break;
          case 'discipline':
            categoryColor = Colors.orange;
            categoryIcon = Icons.gavel;
            break;
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: categoryColor.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(categoryIcon, color: categoryColor, size: 20),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: theme.dividerColor.withAlpha(50),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.date,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(event.title,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(event.description, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
