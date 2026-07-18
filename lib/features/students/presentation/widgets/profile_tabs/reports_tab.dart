import 'package:flutter/material.dart';
import '../../../data/models/student_model.dart';
import '../../../../../core/theme/app_theme.dart';

class ReportsTab extends StatelessWidget {
  final StudentDetails details;
  const ReportsTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reports = details.reports;

    if (reports.isEmpty) {
      return Center(child: Text('No reports available.', style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor.withAlpha(25),
              child: const Icon(Icons.picture_as_pdf, color: AppTheme.primaryColor),
            ),
            title: Text(report.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${report.type.toUpperCase()} · ${report.date}'),
            trailing: OutlinedButton.icon(
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Download'),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }
}
