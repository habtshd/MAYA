import 'package:flutter/material.dart';

class StudentTeachersScreen extends StatelessWidget {
  const StudentTeachersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Mock Data
    final teachers = [
      {
        'name': 'Prof. Alan Turing',
        'subject': 'Computer Science',
        'email': 'alan.turing@maya.edu',
        'color': Colors.blue,
      },
      {
        'name': 'Dr. Marie Curie',
        'subject': 'Physics & Chemistry',
        'email': 'marie.curie@maya.edu',
        'color': Colors.purple,
      },
      {
        'name': 'Mr. Isaac Newton',
        'subject': 'Advanced Mathematics',
        'email': 'isaac.newton@maya.edu',
        'color': Colors.orange,
      },
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Teachers'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: teachers.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final teacher = teachers[index];
          final color = teacher['color'] as Color;

          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border(left: BorderSide(color: color, width: 4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      (teacher['name'] as String).substring(0, 1),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher['name'] as String,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        teacher['subject'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.message_outlined),
                  color: const Color(0xFFDB8750),
                  tooltip: 'Send Message',
                  onPressed: () {},
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
