import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';

class CommunicationTab extends StatelessWidget {
  final StudentDetails details;
  const CommunicationTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final communications = details.communications;

    if (communications.isEmpty) {
      return Center(
          child: Text('No communication history found.',
              style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: communications.length,
      itemBuilder: (context, index) {
        final comm = communications[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.indigo.withAlpha(25),
                          child: const Icon(Icons.email, color: Colors.indigo),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(comm.subject,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            Text('From: ${comm.sender} · To: ${comm.recipient}',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    Text(comm.date, style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor.withAlpha(25)),
                  ),
                  child: Text(comm.snippet, style: theme.textTheme.bodyMedium),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('View Thread'),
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
