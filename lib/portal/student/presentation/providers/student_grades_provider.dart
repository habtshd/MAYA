import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_grade_model.dart';

final studentGradesProvider = FutureProvider<List<StudentGradeModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));

  return [
    StudentGradeModel(
      id: 'g1',
      subject: 'Advanced Mathematics',
      teacher: 'Dr. Sarah Jenkins',
      term: 'Fall 2026',
      percentage: 95.5,
      letterGrade: 'A',
      credits: 4.0,
    ),
    StudentGradeModel(
      id: 'g2',
      subject: 'Physics II',
      teacher: 'Mr. Robert Chen',
      term: 'Fall 2026',
      percentage: 88.0,
      letterGrade: 'B+',
      credits: 4.0,
    ),
    StudentGradeModel(
      id: 'g3',
      subject: 'World History',
      teacher: 'Mrs. Emily White',
      term: 'Fall 2026',
      percentage: 92.5,
      letterGrade: 'A-',
      credits: 3.0,
    ),
    StudentGradeModel(
      id: 'g4',
      subject: 'Computer Science',
      teacher: 'Mr. David Miller',
      term: 'Fall 2026',
      percentage: 97.0,
      letterGrade: 'A+',
      credits: 4.0,
    ),
    StudentGradeModel(
      id: 'g5',
      subject: 'English Literature',
      teacher: 'Ms. Alice Brown',
      term: 'Fall 2026',
      percentage: 85.0,
      letterGrade: 'B',
      credits: 3.0,
    ),
    StudentGradeModel(
      id: 'g6',
      subject: 'Biology Fundamentals',
      teacher: 'Dr. Lisa Green',
      term: 'Fall 2026',
      percentage: 78.5,
      letterGrade: 'C+',
      credits: 4.0,
    ),
  ];
});
