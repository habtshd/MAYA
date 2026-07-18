import 'package:flutter/material.dart';
import '../../../data/models/student_model.dart';
import '../../../../../core/theme/app_theme.dart';

class DocumentsTab extends StatelessWidget {
  final StudentDetails details;
  const DocumentsTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final documents = details.documents;

    if (documents.isEmpty) {
      return Center(child: Text('No documents uploaded.', style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final doc = documents[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withAlpha(25),
              child: const Icon(Icons.description, color: Colors.blue),
            ),
            title: Text(doc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Category: ${doc.category} · Uploaded: ${doc.uploadDate}'),
                if (doc.expirationDate != null)
                  Text('Expires: ${doc.expirationDate}', style: const TextStyle(color: Colors.red)),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.remove_red_eye),
              onPressed: () {},
              tooltip: 'View Document',
            ),
          ),
        );
      },
    );
  }
}
