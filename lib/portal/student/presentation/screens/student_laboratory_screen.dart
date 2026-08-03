import 'package:flutter/material.dart';

class StudentLaboratoryScreen extends StatelessWidget {
  const StudentLaboratoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final labSessions = [
      {
        'subject': 'Physics',
        'experiment': 'Ohm\'s Law & Resistance',
        'date': 'Oct 12, 2026',
        'time': '10:00 AM - 12:00 PM',
        'room': 'Lab 3 (Physics Lab)',
        'requirements': ['Lab Coat', 'Calculator', 'Notebook'],
        'color': Colors.orange,
      },
      {
        'subject': 'Chemistry',
        'experiment': 'Acid-Base Titration',
        'date': 'Oct 14, 2026',
        'time': '02:00 PM - 04:00 PM',
        'room': 'Lab 1 (Chemistry Lab)',
        'requirements': ['Lab Coat', 'Safety Goggles', 'Gloves'],
        'color': Colors.purple,
      },
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Laboratory'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: labSessions.length,
        separatorBuilder: (context, index) => const SizedBox(height: 24),
        itemBuilder: (context, index) {
          final session = labSessions[index];
          final color = session['color'] as Color;

          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border(top: BorderSide(color: color, width: 6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        session['subject'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Upcoming',
                          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Body
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session['experiment'] as String,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                          const SizedBox(width: 8),
                          Text(
                            '${session['date']} | ${session['time']}',
                            style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.room, size: 16, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                          const SizedBox(width: 8),
                          Text(
                            session['room'] as String,
                            style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Required Materials:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: (session['requirements'] as List<String>).map((req) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: theme.scaffoldBackgroundColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_outline, size: 14, color: color),
                                const SizedBox(width: 6),
                                Text(
                                  req,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: theme.textTheme.bodyMedium?.color,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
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
