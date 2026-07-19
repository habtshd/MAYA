class AcademicYear {
  final String id;
  final String name; // e.g., "2026 / 2027"
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  AcademicYear({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.isActive = false,
  });

  factory AcademicYear.fromJson(Map<String, dynamic> json) {
    return AcademicYear(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime.now(),
      isActive: json['isActive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
    };
  }
}

class AcademicTerm {
  final String id;
  final String yearId;
  final String name; // e.g., "Term 1"
  final DateTime startDate;
  final DateTime endDate;

  AcademicTerm({
    required this.id,
    required this.yearId,
    required this.name,
    required this.startDate,
    required this.endDate,
  });

  factory AcademicTerm.fromJson(Map<String, dynamic> json) {
    return AcademicTerm(
      id: json['id'] as String? ?? '',
      yearId: json['yearId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'yearId': yearId,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }
}

class CurriculumModel {
  final String id;
  final String name;
  final String description;
  final List<String> supportedGrades;
  final int subjectCount;

  CurriculumModel({
    required this.id,
    required this.name,
    required this.description,
    required this.supportedGrades,
    required this.subjectCount,
  });

  factory CurriculumModel.fromJson(Map<String, dynamic> json) {
    return CurriculumModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      supportedGrades: (json['supportedGrades'] as List?)?.map((e) => e.toString()).toList() ?? [],
      subjectCount: json['subjectCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'supportedGrades': supportedGrades,
      'subjectCount': subjectCount,
    };
  }
}

class AcademicSubject {
  final String id;
  final String code;
  final String name;
  final String department;
  final List<String> gradeLevels;
  final int teacherCount;
  final int classCount;
  final String assessmentType;

  AcademicSubject({
    required this.id,
    required this.code,
    required this.name,
    required this.department,
    required this.gradeLevels,
    required this.teacherCount,
    required this.classCount,
    required this.assessmentType,
  });

  factory AcademicSubject.fromJson(Map<String, dynamic> json) {
    return AcademicSubject(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      department: json['department'] as String? ?? '',
      gradeLevels: (json['gradeLevels'] as List?)?.map((e) => e.toString()).toList() ?? [],
      teacherCount: json['teacherCount'] as int? ?? 0,
      classCount: json['classCount'] as int? ?? 0,
      assessmentType: json['assessmentType'] as String? ?? 'Mixed',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'department': department,
      'gradeLevels': gradeLevels,
      'teacherCount': teacherCount,
      'classCount': classCount,
      'assessmentType': assessmentType,
    };
  }
}

class AcademicAssessment {
  final String? academicYear;
  final String? term;
  final int? maxScore;
  final String? gradingMethod;
  final String id;
  final String title;
  final String type; // Quiz, Midterm, Final Exam
  final String subject;
  final String gradeLevel;
  final String className;
  final DateTime date;
  final String teacher;
  final String status; // Upcoming, Completed

  AcademicAssessment({
    required this.id,
    required this.title,
    this.academicYear,
    this.term,
    this.maxScore,
    this.gradingMethod,
    required this.type,
    required this.subject,
    required this.gradeLevel,
    required this.className,
    required this.date,
    required this.teacher,
    required this.status,
  });

  factory AcademicAssessment.fromJson(Map<String, dynamic> json) {
    return AcademicAssessment(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      gradeLevel: json['gradeLevel'] as String? ?? '',
      className: json['className'] as String? ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      teacher: json['teacher'] as String? ?? '',
      status: json['status'] as String? ?? 'Upcoming',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'academicYear': academicYear,
      'term': term,
      'maxScore': maxScore,
      'gradingMethod': gradingMethod,
      'type': type,
      'subject': subject,
      'gradeLevel': gradeLevel,
      'className': className,
      'date': date.toIso8601String(),
      'teacher': teacher,
      'status': status,
    };
  }
}

class GradingScale {
  final String grade;
  final int minPercentage;
  final int maxPercentage;
  final String gpa;
  final String description;

  GradingScale({
    required this.grade,
    required this.minPercentage,
    required this.maxPercentage,
    required this.gpa,
    required this.description,
  });

  factory GradingScale.fromJson(Map<String, dynamic> json) {
    return GradingScale(
      grade: json['grade'] as String? ?? '',
      minPercentage: json['minPercentage'] as int? ?? 0,
      maxPercentage: json['maxPercentage'] as int? ?? 100,
      gpa: json['gpa'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'grade': grade,
      'minPercentage': minPercentage,
      'maxPercentage': maxPercentage,
      'gpa': gpa,
      'description': description,
    };
  }
}

class SubjectPerformance {
  final String id;
  final String subjectName;
  final String gradeLevel;
  final String className;
  final double averageScore;
  final int studentsAssessed;
  final int totalStudents;
  final double completionRate;
  final String trend; // Improving, Declining, Stable

  SubjectPerformance({
    required this.id,
    required this.subjectName,
    required this.gradeLevel,
    required this.className,
    required this.averageScore,
    required this.studentsAssessed,
    required this.totalStudents,
    required this.completionRate,
    required this.trend,
  });

  factory SubjectPerformance.fromJson(Map<String, dynamic> json) {
    return SubjectPerformance(
      id: json['id'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      gradeLevel: json['gradeLevel'] as String? ?? '',
      className: json['className'] as String? ?? '',
      averageScore: (json['averageScore'] as num?)?.toDouble() ?? 0.0,
      studentsAssessed: json['studentsAssessed'] as int? ?? 0,
      totalStudents: json['totalStudents'] as int? ?? 0,
      completionRate: (json['completionRate'] as num?)?.toDouble() ?? 0.0,
      trend: json['trend'] as String? ?? 'Stable',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectName': subjectName,
      'gradeLevel': gradeLevel,
      'className': className,
      'averageScore': averageScore,
      'studentsAssessed': studentsAssessed,
      'totalStudents': totalStudents,
      'completionRate': completionRate,
      'trend': trend,
    };
  }
}

class GradeLevelModel {
  final String id;
  final String name;
  final String code;
  final String section;
  final String curriculum;
  final String ageRange;

  GradeLevelModel({
    required this.id,
    required this.name,
    required this.code,
    required this.section,
    required this.curriculum,
    required this.ageRange,
  });

  factory GradeLevelModel.fromJson(Map<String, dynamic> json) {
    return GradeLevelModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      section: json['section'] as String? ?? '',
      curriculum: json['curriculum'] as String? ?? '',
      ageRange: json['ageRange'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'section': section,
      'curriculum': curriculum,
      'ageRange': ageRange,
    };
  }
}
