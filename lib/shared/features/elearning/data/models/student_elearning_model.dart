class StudentElearningModel {
  final int enrolledCourses;
  final int assignmentsDue;
  final double overallProgress;
  final double averageGrade;
  final List<EnrolledCourse> courses;
  final List<UpcomingDeadline> upcomingDeadlines;
  final List<RecentGrade> recentGrades;

  StudentElearningModel({
    required this.enrolledCourses,
    required this.assignmentsDue,
    required this.overallProgress,
    required this.averageGrade,
    required this.courses,
    required this.upcomingDeadlines,
    required this.recentGrades,
  });
}

class EnrolledCourse {
  final String id;
  final String title;
  final String instructor;
  final String nextModule;
  final double progress;

  EnrolledCourse({
    required this.id,
    required this.title,
    required this.instructor,
    required this.nextModule,
    required this.progress,
  });
}

class UpcomingDeadline {
  final String id;
  final String courseName;
  final String title;
  final DateTime dueDate;

  UpcomingDeadline({
    required this.id,
    required this.courseName,
    required this.title,
    required this.dueDate,
  });
}

class RecentGrade {
  final String id;
  final String courseName;
  final String assignmentName;
  final String grade; // e.g. "A-", "B+", "95/100"
  final DateTime gradedAt;

  RecentGrade({
    required this.id,
    required this.courseName,
    required this.assignmentName,
    required this.grade,
    required this.gradedAt,
  });
}
