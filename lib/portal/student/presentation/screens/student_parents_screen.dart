import 'package:flutter/material.dart';

class StudentParentsScreen extends StatelessWidget {
  const StudentParentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Mock Data
    final parents = [
      {
        'name': 'Sarah Johnson',
        'relationship': 'Mother',
        'phone': '+1 (555) 987-6543',
        'email': 'sarah.j@email.com',
        'isPrimary': true,
      },
      {
        'name': 'Mark Johnson',
        'relationship': 'Father',
        'phone': '+1 (555) 345-6789',
        'email': 'mark.j@email.com',
        'isPrimary': false,
      },
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Parents'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: parents.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final parent = parents[index];
          final isPrimary = parent['isPrimary'] as bool;

          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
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
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDB8750).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person,
                      size: 32,
                      color: Color(0xFFDB8750),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            parent['name'] as String,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.titleLarge?.color,
                            ),
                          ),
                          if (isPrimary) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Primary',
                                style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        parent['relationship'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFDB8750),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.phone, size: 14, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                          const SizedBox(width: 6),
                          Text(
                            parent['phone'] as String,
                            style: TextStyle(fontSize: 13, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.message_outlined, color: Colors.blue),
                      onPressed: () {},
                      tooltip: 'Message',
                    ),
                    IconButton(
                      icon: const Icon(Icons.call_outlined, color: Colors.green),
                      onPressed: () {},
                      tooltip: 'Call',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
