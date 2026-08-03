import 'package:flutter/material.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  final List<Map<String, dynamic>> _students = [
    {'name': 'Alice Smith', 'id': 'STU001', 'status': 'Present'},
    {'name': 'Bob Johnson', 'id': 'STU002', 'status': 'Absent'},
    {'name': 'Charlie Brown', 'id': 'STU003', 'status': 'Late'},
    {'name': 'Diana Prince', 'id': 'STU004', 'status': 'Present'},
    {'name': 'Evan Wright', 'id': 'STU005', 'status': 'Present'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Take Attendance'),
        backgroundColor: theme.cardColor,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Save', style: TextStyle(color: Color(0xFFDB8750), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header / Class Selector
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.1))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grade 10 Math',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Oct 12, 2026 • Room 101',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  label: const Text('Change Class'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.scaffoldBackgroundColor,
                    foregroundColor: theme.textTheme.bodyLarge?.color,
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
          
          // Student List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: _students.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final student = _students[index];
                return _buildStudentRow(theme, index, student);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentRow(ThemeData theme, int index, Map<String, dynamic> student) {
    final status = student['status'] as String;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFDB8750).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                student['name'].toString().substring(0, 1),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFDB8750), fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student['name'] as String,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                Text(
                  student['id'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          // Toggle Buttons
          Row(
            children: [
              _buildStatusButton(index, 'Present', Icons.check, Colors.green, status == 'Present'),
              const SizedBox(width: 8),
              _buildStatusButton(index, 'Absent', Icons.close, Colors.red, status == 'Absent'),
              const SizedBox(width: 8),
              _buildStatusButton(index, 'Late', Icons.schedule, Colors.orange, status == 'Late'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(int index, String label, IconData icon, Color color, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          _students[index]['status'] = label;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? color : Colors.grey.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
