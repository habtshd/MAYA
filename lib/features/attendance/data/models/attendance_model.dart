class DailyAttendanceRecord {
  final String id;
  final String studentId;
  final String studentName;
  final String avatarUrl;
  final String grade;
  final String section;
  final DateTime date;
  final DateTime? checkInTime;
  final String status; // present, absent, late, excused, not_marked
  final String recordedBy;
  final String? notes;

  const DailyAttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.avatarUrl,
    required this.grade,
    required this.section,
    required this.date,
    this.checkInTime,
    required this.status,
    required this.recordedBy,
    this.notes,
  });

  factory DailyAttendanceRecord.fromJson(Map<String, dynamic> json) {
    return DailyAttendanceRecord(
      id: json['id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      section: json['section'] as String? ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      checkInTime: json['checkInTime'] != null ? DateTime.tryParse(json['checkInTime']) : null,
      status: json['status'] as String? ?? 'not_marked',
      recordedBy: json['recordedBy'] as String? ?? '',
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'avatarUrl': avatarUrl,
      'grade': grade,
      'section': section,
      'date': date.toIso8601String(),
      'checkInTime': checkInTime?.toIso8601String(),
      'status': status,
      'recordedBy': recordedBy,
      'notes': notes,
    };
  }

  DailyAttendanceRecord copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? avatarUrl,
    String? grade,
    String? section,
    DateTime? date,
    DateTime? checkInTime,
    String? status,
    String? recordedBy,
    String? notes,
  }) {
    return DailyAttendanceRecord(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      date: date ?? this.date,
      checkInTime: checkInTime ?? this.checkInTime,
      status: status ?? this.status,
      recordedBy: recordedBy ?? this.recordedBy,
      notes: notes ?? this.notes,
    );
  }
}

class AttendanceSummary {
  final int totalStudents;
  final int present;
  final int absent;
  final int late;
  final int excused;

  const AttendanceSummary({
    required this.totalStudents,
    required this.present,
    required this.absent,
    required this.late,
    required this.excused,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      totalStudents: json['totalStudents'] as int? ?? 0,
      present: json['present'] as int? ?? 0,
      absent: json['absent'] as int? ?? 0,
      late: json['late'] as int? ?? 0,
      excused: json['excused'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalStudents': totalStudents,
      'present': present,
      'absent': absent,
      'late': late,
      'excused': excused,
    };
  }

  double get presentPercentage => totalStudents == 0 ? 0 : (present / totalStudents) * 100;
  double get absentPercentage => totalStudents == 0 ? 0 : (absent / totalStudents) * 100;
  double get latePercentage => totalStudents == 0 ? 0 : (late / totalStudents) * 100;
  double get excusedPercentage => totalStudents == 0 ? 0 : (excused / totalStudents) * 100;
}

class AttendanceAnalytics {
  final List<DailyTrend> weeklyTrends;
  final double monthlyAverage;
  final List<StudentAbsenceAlert> frequentAbsences;

  const AttendanceAnalytics({
    required this.weeklyTrends,
    required this.monthlyAverage,
    required this.frequentAbsences,
  });

  factory AttendanceAnalytics.fromJson(Map<String, dynamic> json) {
    return AttendanceAnalytics(
      weeklyTrends: (json['weeklyTrends'] as List?)?.map((x) => DailyTrend.fromJson(x)).toList() ?? [],
      monthlyAverage: (json['monthlyAverage'] as num?)?.toDouble() ?? 0.0,
      frequentAbsences: (json['frequentAbsences'] as List?)?.map((x) => StudentAbsenceAlert.fromJson(x)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weeklyTrends': weeklyTrends.map((x) => x.toJson()).toList(),
      'monthlyAverage': monthlyAverage,
      'frequentAbsences': frequentAbsences.map((x) => x.toJson()).toList(),
    };
  }
}

class DailyTrend {
  final String day;
  final double percentage;

  const DailyTrend({required this.day, required this.percentage});

  factory DailyTrend.fromJson(Map<String, dynamic> json) {
    return DailyTrend(
      day: json['day'] as String? ?? '',
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'percentage': percentage,
    };
  }
}

class StudentAbsenceAlert {
  final String studentId;
  final String studentName;
  final int absenceCount;

  const StudentAbsenceAlert({
    required this.studentId,
    required this.studentName,
    required this.absenceCount,
  });

  factory StudentAbsenceAlert.fromJson(Map<String, dynamic> json) {
    return StudentAbsenceAlert(
      studentId: json['studentId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      absenceCount: json['absenceCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'absenceCount': absenceCount,
    };
  }
}
