import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_assignment_model.dart';

final studentAssignmentsProvider = FutureProvider<List<StudentAssignmentModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));

  return [
    StudentAssignmentModel(
      id: 'a1',
      title: 'Calculus Problem Set 4',
      subject: 'Advanced Mathematics',
      dueDate: 'Today, 11:59 PM',
      status: AssignmentStatus.pending,
      type: AssignmentType.assignment,
      themeColor: Colors.blue,
    ),
    StudentAssignmentModel(
      id: 'a2',
      title: 'Physics Lab Report: Kinematics',
      subject: 'Physics II',
      dueDate: 'Tomorrow, 08:00 AM',
      status: AssignmentStatus.pending,
      type: AssignmentType.homework,
      themeColor: Colors.orange,
    ),
    StudentAssignmentModel(
      id: 'a3',
      title: 'History Essay Draft',
      subject: 'World History',
      dueDate: 'Yesterday, 11:59 PM',
      status: AssignmentStatus.overdue,
      type: AssignmentType.assignment,
      themeColor: Colors.green,
    ),
    StudentAssignmentModel(
      id: 'a4',
      title: 'Computer Science Project Alpha',
      subject: 'Computer Science',
      dueDate: 'Oct 15, 2026',
      status: AssignmentStatus.submitted,
      type: AssignmentType.assignment,
      themeColor: Colors.purple,
    ),
    StudentAssignmentModel(
      id: 'a5',
      title: 'Midterm Essay on Shakespeare',
      subject: 'English Literature',
      dueDate: 'Oct 10, 2026',
      status: AssignmentStatus.graded,
      type: AssignmentType.homework,
      score: '92/100',
      themeColor: Colors.teal,
    ),
    StudentAssignmentModel(
      id: 'a6',
      title: 'Biology Worksheet 2',
      subject: 'Biology Fundamentals',
      dueDate: 'Oct 05, 2026',
      status: AssignmentStatus.graded,
      type: AssignmentType.homework,
      score: '88/100',
      themeColor: Colors.redAccent,
    ),
  ];
});
