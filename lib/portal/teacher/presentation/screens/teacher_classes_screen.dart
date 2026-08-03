import 'package:flutter/material.dart';

class TeacherClassesScreen extends StatelessWidget {
  const TeacherClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final classes = [
      {
        'subject': 'Grade 10 Math',
        'students': 30,
        'room': 'Room 101',
        'time': '08:00 AM',
        'color': Colors.blue,
      },
      {
        'subject': 'Grade 11 Physics',
        'students': 25,
        'room': 'Lab 2',
        'time': '10:00 AM',
        'color': Colors.purple,
      },
      {
        'subject': 'Grade 12 CS',
        'students': 20,
        'room': 'Computer Lab',
        'time': '01:00 PM',
        'color': Colors.orange,
      },
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Classes'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.9,
        ),
        itemCount: classes.length,
        itemBuilder: (context, index) {
          final c = classes[index];
          final color = c['color'] as Color;

          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border(top: BorderSide(color: color, width: 4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.class_, color: color),
                ),
                const SizedBox(height: 12),
                Text(
                  c['subject'] as String,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Icon(Icons.people, size: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                    const SizedBox(width: 4),
                    Text(
                      '${c['students']} Students',
                      style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.room, size: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                    const SizedBox(width: 4),
                    Text(
                      c['room'] as String,
                      style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: color,
                      side: BorderSide(color: color.withValues(alpha: 0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('View Class', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
