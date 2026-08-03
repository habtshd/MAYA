class TeacherElearningModel {
  final int activeCourses;
  final int totalStudents;
  final int pendingGrading;
  final double averageEngagement;
  final List<Course> courses;
  final List<UpcomingClass> upcomingClasses;
  final List<Submission> recentSubmissions;

  TeacherElearningModel({
    required this.activeCourses,
    required this.totalStudents,
    required this.pendingGrading,
    required this.averageEngagement,
    required this.courses,
    required this.upcomingClasses,
    required this.recentSubmissions,
  });
}

class Course {
  final String id;
  final String title;
  final String description;
  final int studentCount;
  final double progress; // 0.0 to 1.0

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.studentCount,
    required this.progress,
  });
}

class UpcomingClass {
  final String id;
  final String courseName;
  final String topic;
  final DateTime startTime;
  final int durationMinutes;

  UpcomingClass({
    required this.id,
    required this.courseName,
    required this.topic,
    required this.startTime,
    required this.durationMinutes,
  });
}

class Submission {
  final String id;
  final String studentName;
  final String assignmentName;
  final String courseName;
  final DateTime submittedAt;
  final bool isGraded;

  Submission({
    required this.id,
    required this.studentName,
    required this.assignmentName,
    required this.courseName,
    required this.submittedAt,
    required this.isGraded,
  });
}
