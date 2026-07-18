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
}

class DailyTrend {
  final String day;
  final double percentage;

  const DailyTrend({required this.day, required this.percentage});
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
}
