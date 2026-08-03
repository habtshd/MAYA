import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/elearning/data/models/teacher_elearning_model.dart';

final teacherElearningProvider = FutureProvider<TeacherElearningModel>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));

  return TeacherElearningModel(
    activeCourses: 5,
    totalStudents: 142,
    pendingGrading: 18,
    averageEngagement: 87.5,
    courses: [
      Course(
        id: 'c1',
        title: 'Advanced Mathematics 101',
        description: 'Calculus and analytical geometry.',
        studentCount: 35,
        progress: 0.65,
      ),
      Course(
        id: 'c2',
        title: 'Physics & Mechanics',
        description: 'Newtonian mechanics and thermodynamics.',
        studentCount: 42,
        progress: 0.40,
      ),
      Course(
        id: 'c3',
        title: 'Computer Science Basics',
        description: 'Introduction to Python and algorithms.',
        studentCount: 28,
        progress: 0.85,
      ),
      Course(
        id: 'c4',
        title: 'World History',
        description: 'Modern era historical events.',
        studentCount: 37,
        progress: 0.25,
      ),
    ],
    upcomingClasses: [
      UpcomingClass(
        id: 'uc1',
        courseName: 'Advanced Mathematics 101',
        topic: 'Derivatives and Integrals',
        startTime: DateTime.now().add(const Duration(hours: 2)),
        durationMinutes: 45,
      ),
      UpcomingClass(
        id: 'uc2',
        courseName: 'Computer Science Basics',
        topic: 'Sorting Algorithms',
        startTime: DateTime.now().add(const Duration(days: 1, hours: 3)),
        durationMinutes: 60,
      ),
    ],
    recentSubmissions: [
      Submission(
        id: 's1',
        studentName: 'Emma Watson',
        assignmentName: 'Calculus Quiz 1',
        courseName: 'Advanced Mathematics 101',
        submittedAt: DateTime.now().subtract(const Duration(hours: 1)),
        isGraded: false,
      ),
      Submission(
        id: 's2',
        studentName: 'John Doe',
        assignmentName: 'Python Project',
        courseName: 'Computer Science Basics',
        submittedAt: DateTime.now().subtract(const Duration(hours: 3)),
        isGraded: false,
      ),
      Submission(
        id: 's3',
        studentName: 'Alice Smith',
        assignmentName: 'History Essay',
        courseName: 'World History',
        submittedAt: DateTime.now().subtract(const Duration(hours: 5)),
        isGraded: true,
      ),
      Submission(
        id: 's4',
        studentName: 'Bob Brown',
        assignmentName: 'Physics Lab Report',
        courseName: 'Physics & Mechanics',
        submittedAt: DateTime.now().subtract(const Duration(days: 1)),
        isGraded: false,
      ),
    ],
  );
});
