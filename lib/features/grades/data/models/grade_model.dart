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

  factory GradeEntryModel.fromJson(Map<String, dynamic> json) {
    return GradeEntryModel(
      id: json['id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      assessmentId: json['assessmentId'] as String? ?? '',
      assessmentName: json['assessmentName'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      maxScore: (json['maxScore'] as num?)?.toDouble() ?? 100.0,
      status: json['status'] as String? ?? 'Not Graded',
      feedback: json['feedback'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'avatarUrl': avatarUrl,
      'classId': classId,
      'subject': subject,
      'assessmentId': assessmentId,
      'assessmentName': assessmentName,
      'score': score,
      'maxScore': maxScore,
      'status': status,
      'feedback': feedback,
    };
  }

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

  factory AssessmentModel.fromJson(Map<String, dynamic> json) {
    return AssessmentModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      maxScore: (json['maxScore'] as num?)?.toDouble() ?? 100.0,
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      category: json['category'] as String? ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subject': subject,
      'classId': classId,
      'maxScore': maxScore,
      'date': date.toIso8601String(),
      'category': category,
      'weight': weight,
    };
  }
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

  factory GradeSummary.fromJson(Map<String, dynamic> json) {
    return GradeSummary(
      totalStudents: json['totalStudents'] as int? ?? 0,
      averageGrade: (json['averageGrade'] as num?)?.toDouble() ?? 0.0,
      highestGrade: (json['highestGrade'] as num?)?.toDouble() ?? 0.0,
      lowestGrade: (json['lowestGrade'] as num?)?.toDouble() ?? 0.0,
      pendingAssessments: json['pendingAssessments'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalStudents': totalStudents,
      'averageGrade': averageGrade,
      'highestGrade': highestGrade,
      'lowestGrade': lowestGrade,
      'pendingAssessments': pendingAssessments,
    };
  }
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

  factory GradeAnalytics.fromJson(Map<String, dynamic> json) {
    return GradeAnalytics(
      gradeDistribution: (json['gradeDistribution'] as List?)?.map((e) => DistributionPoint.fromJson(e)).toList() ?? [],
      averageTrend: (json['averageTrend'] as List?)?.map((e) => TrendPoint.fromJson(e)).toList() ?? [],
      topPerformers: (json['topPerformers'] as List?)?.map((e) => e.toString()).toList() ?? [],
      needsSupport: (json['needsSupport'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gradeDistribution': gradeDistribution.map((e) => e.toJson()).toList(),
      'averageTrend': averageTrend.map((e) => e.toJson()).toList(),
      'topPerformers': topPerformers,
      'needsSupport': needsSupport,
    };
  }
}

class DistributionPoint {
  final String gradeLabel;
  final int count;

  const DistributionPoint({required this.gradeLabel, required this.count});

  factory DistributionPoint.fromJson(Map<String, dynamic> json) {
    return DistributionPoint(
      gradeLabel: json['gradeLabel'] as String? ?? '',
      count: json['count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gradeLabel': gradeLabel,
      'count': count,
    };
  }
}

class TrendPoint {
  final String period;
  final double average;

  const TrendPoint({required this.period, required this.average});

  factory TrendPoint.fromJson(Map<String, dynamic> json) {
    return TrendPoint(
      period: json['period'] as String? ?? '',
      average: (json['average'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': period,
      'average': average,
    };
  }
}
