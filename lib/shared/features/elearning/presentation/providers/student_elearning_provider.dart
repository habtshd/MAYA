import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/elearning/data/models/student_elearning_model.dart';

final studentElearningProvider = FutureProvider<StudentElearningModel>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));

  return StudentElearningModel(
    enrolledCourses: 4,
    assignmentsDue: 3,
    overallProgress: 0.72,
    averageGrade: 92.5,
    courses: [
      EnrolledCourse(
        id: 'c1',
        title: 'Advanced Mathematics 101',
        instructor: 'Dr. John Smith',
        nextModule: 'Module 4: Integrals',
        progress: 0.65,
      ),
      EnrolledCourse(
        id: 'c2',
        title: 'Computer Science Basics',
        instructor: 'Prof. Alice Turing',
        nextModule: 'Module 7: Binary Search',
        progress: 0.85,
      ),
      EnrolledCourse(
        id: 'c3',
        title: 'World History',
        instructor: 'Mr. David Attenborough',
        nextModule: 'Module 2: The Renaissance',
        progress: 0.25,
      ),
    ],
    upcomingDeadlines: [
      UpcomingDeadline(
        id: 'd1',
        courseName: 'Advanced Mathematics 101',
        title: 'Midterm Exam Preparation',
        dueDate: DateTime.now().add(const Duration(days: 2)),
      ),
      UpcomingDeadline(
        id: 'd2',
        courseName: 'Computer Science Basics',
        title: 'Python Final Project',
        dueDate: DateTime.now().add(const Duration(days: 4)),
      ),
      UpcomingDeadline(
        id: 'd3',
        courseName: 'World History',
        title: 'Essay: Industrial Revolution',
        dueDate: DateTime.now().add(const Duration(days: 7)),
      ),
    ],
    recentGrades: [
      RecentGrade(
        id: 'g1',
        courseName: 'Computer Science Basics',
        assignmentName: 'Quiz 3: Loops',
        grade: 'A',
        gradedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      RecentGrade(
        id: 'g2',
        courseName: 'Advanced Mathematics 101',
        assignmentName: 'Homework 2',
        grade: '95/100',
        gradedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ],
  );
});
