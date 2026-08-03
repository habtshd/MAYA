import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_exam_model.dart';

final studentExamsProvider = FutureProvider<List<StudentExamModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));

  final now = DateTime.now();

  return [
    StudentExamModel(
      id: 'e1',
      subject: 'Advanced Mathematics',
      examTitle: 'Midterm Calculus Exam',
      dateTime: now.add(const Duration(days: 2, hours: 2)),
      durationMinutes: 120,
      room: 'Main Hall - Seat A42',
      status: ExamStatus.upcoming,
      themeColor: Colors.blue,
    ),
    StudentExamModel(
      id: 'e2',
      subject: 'Physics II',
      examTitle: 'Kinematics Practical',
      dateTime: now.add(const Duration(days: 5, hours: 5)),
      durationMinutes: 90,
      room: 'Lab 3',
      status: ExamStatus.upcoming,
      themeColor: Colors.orange,
    ),
    StudentExamModel(
      id: 'e3',
      subject: 'World History',
      examTitle: 'Unit 2 Assessment',
      dateTime: now.subtract(const Duration(days: 10)),
      durationMinutes: 60,
      room: 'Room 302',
      status: ExamStatus.completed,
      themeColor: Colors.green,
    ),
    StudentExamModel(
      id: 'e4',
      subject: 'Computer Science',
      examTitle: 'Algorithms Quiz',
      dateTime: now.subtract(const Duration(days: 14)),
      durationMinutes: 45,
      room: 'Computer Lab 1',
      status: ExamStatus.completed,
      themeColor: Colors.purple,
    ),
  ];
});
