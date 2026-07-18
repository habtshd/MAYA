class GradeEntryModel {
  final String id;
  final String studentId;
  final String studentName;
  final String avatarUrl;
  final String classId;
  final String subject;
  final String assessmentId;
  final String assessmentName;
  final double score;
  final double maxScore;
  final String status; // Not Graded, Draft, Published, Reviewed
  final String? feedback;

  const GradeEntryModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.avatarUrl,
    required this.classId,
    required this.subject,
    required this.assessmentId,
    required this.assessmentName,
    required this.score,
    required this.maxScore,
    required this.status,
    this.feedback,
  });

  double get percentage => maxScore > 0 ? (score / maxScore) * 100 : 0.0;

  String get letterGrade {
    final p = percentage;
    if (p >= 90) return 'A';
    if (p >= 80) return 'B';
    if (p >= 70) return 'C';
    if (p >= 60) return 'D';
    return 'F';
  }

  GradeEntryModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? avatarUrl,
    String? classId,
    String? subject,
    String? assessmentId,
    String? assessmentName,
    double? score,
    double? maxScore,
    String? status,
    String? feedback,
  }) {
    return GradeEntryModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      classId: classId ?? this.classId,
      subject: subject ?? this.subject,
      assessmentId: assessmentId ?? this.assessmentId,
      assessmentName: assessmentName ?? this.assessmentName,
      score: score ?? this.score,
      maxScore: maxScore ?? this.maxScore,
      status: status ?? this.status,
      feedback: feedback ?? this.feedback,
    );
  }
}

class AssessmentModel {
  final String id;
  final String name;
  final String subject;
  final String classId;
  final double maxScore;
  final DateTime date;
  final String category; // e.g. Homework, Quiz, Exam
  final double weight;

  const AssessmentModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.classId,
    required this.maxScore,
    required this.date,
    required this.category,
    required this.weight,
  });
}

class GradeSummary {
  final int totalStudents;
  final double averageGrade;
  final double highestGrade;
  final double lowestGrade;
  final int pendingAssessments;

  const GradeSummary({
    required this.totalStudents,
    required this.averageGrade,
    required this.highestGrade,
    required this.lowestGrade,
    required this.pendingAssessments,
  });
}

class GradeAnalytics {
  final List<DistributionPoint> gradeDistribution;
  final List<TrendPoint> averageTrend;
  final List<String> topPerformers;
  final List<String> needsSupport;

  const GradeAnalytics({
    required this.gradeDistribution,
    required this.averageTrend,
    required this.topPerformers,
    required this.needsSupport,
  });
}

class DistributionPoint {
  final String gradeLabel;
  final int count;

  const DistributionPoint({required this.gradeLabel, required this.count});
}

class TrendPoint {
  final String period;
  final double average;

  const TrendPoint({required this.period, required this.average});
}
