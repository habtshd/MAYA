import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_course_model.dart';

final studentCoursesProvider = FutureProvider<List<StudentCourseModel>>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(milliseconds: 600));

  return [
    StudentCourseModel(
      id: 'c1',
      name: 'Advanced Mathematics',
      code: 'MATH-401',
      teacherName: 'Dr. Sarah Jenkins',
      teacherAvatarUrl: 'SJ',
      progress: 0.85,
      currentGrade: 'A',
      nextClassTime: 'Today, 08:00 AM',
      nextClassRoom: 'Room 302',
      themeColor: Colors.blue,
    ),
    StudentCourseModel(
      id: 'c2',
      name: 'Physics II',
      code: 'PHYS-202',
      teacherName: 'Mr. Robert Chen',
      teacherAvatarUrl: 'RC',
      progress: 0.72,
      currentGrade: 'B+',
      nextClassTime: 'Today, 09:45 AM',
      nextClassRoom: 'Lab 4',
      themeColor: Colors.orange,
    ),
    StudentCourseModel(
      id: 'c3',
      name: 'World History',
      code: 'HIST-301',
      teacherName: 'Mrs. Emily White',
      teacherAvatarUrl: 'EW',
      progress: 0.92,
      currentGrade: 'A+',
      nextClassTime: 'Today, 11:30 AM',
      nextClassRoom: 'Room 105',
      themeColor: Colors.green,
    ),
    StudentCourseModel(
      id: 'c4',
      name: 'Computer Science',
      code: 'COMP-101',
      teacherName: 'Mr. David Miller',
      teacherAvatarUrl: 'DM',
      progress: 0.88,
      currentGrade: 'A-',
      nextClassTime: 'Tomorrow, 01:45 PM',
      nextClassRoom: 'Lab 1',
      themeColor: Colors.purple,
    ),
    StudentCourseModel(
      id: 'c5',
      name: 'English Literature',
      code: 'ENGL-205',
      teacherName: 'Ms. Alice Brown',
      teacherAvatarUrl: 'AB',
      progress: 0.78,
      currentGrade: 'B',
      nextClassTime: 'Tomorrow, 10:00 AM',
      nextClassRoom: 'Room 201',
      themeColor: Colors.teal,
    ),
    StudentCourseModel(
      id: 'c6',
      name: 'Biology Fundamentals',
      code: 'BIOL-101',
      teacherName: 'Dr. Lisa Green',
      teacherAvatarUrl: 'LG',
      progress: 0.65,
      currentGrade: 'C+',
      nextClassTime: 'Wed, 09:00 AM',
      nextClassRoom: 'Lab 2',
      themeColor: Colors.redAccent,
    ),
  ];
});
