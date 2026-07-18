import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  // In-memory mock data for demonstration
  final List<DailyAttendanceRecord> _mockRecords = [
    DailyAttendanceRecord(
      id: '1',
      studentId: 'S001',
      studentName: 'Alice Johnson',
      avatarUrl: '',
      grade: 'Grade 10',
      section: 'A',
      date: DateTime.now(),
      checkInTime: DateTime.now().subtract(const Duration(hours: 1)),
      status: 'present',
      recordedBy: 'Mr. Smith',
    ),
    DailyAttendanceRecord(
      id: '2',
      studentId: 'S002',
      studentName: 'Bob Williams',
      avatarUrl: '',
      grade: 'Grade 10',
      section: 'A',
      date: DateTime.now(),
      status: 'absent',
      recordedBy: 'Mr. Smith',
      notes: 'Reported sick',
    ),
    DailyAttendanceRecord(
      id: '3',
      studentId: 'S003',
      studentName: 'Charlie Brown',
      avatarUrl: '',
      grade: 'Grade 10',
      section: 'A',
      date: DateTime.now(),
      checkInTime: DateTime.now().subtract(const Duration(minutes: 10)),
      status: 'late',
      recordedBy: 'Mr. Smith',
    ),
    DailyAttendanceRecord(
      id: '4',
      studentId: 'S004',
      studentName: 'Diana Prince',
      avatarUrl: '',
      grade: 'Grade 10',
      section: 'A',
      date: DateTime.now(),
      status: 'excused',
      recordedBy: 'Mr. Smith',
      notes: 'Family event',
    ),
    DailyAttendanceRecord(
      id: '5',
      studentId: 'S005',
      studentName: 'Evan Wright',
      avatarUrl: '',
      grade: 'Grade 10',
      section: 'A',
      date: DateTime.now(),
      status: 'not_marked',
      recordedBy: '',
    ),
    DailyAttendanceRecord(
      id: '6',
      studentId: 'S006',
      studentName: 'Fiona Gallagher',
      avatarUrl: '',
      grade: 'Grade 10',
      section: 'A',
      date: DateTime.now(),
      status: 'not_marked',
      recordedBy: '',
    ),
  ];

  Future<List<DailyAttendanceRecord>> getAttendanceForDate(DateTime date, {String? classFilter}) async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate network
    // For mock purposes, just return the list ignoring the exact date match
    if (classFilter != null && classFilter.isNotEmpty && classFilter != 'All Classes') {
      return _mockRecords.where((r) => r.grade == classFilter).toList();
    }
    return List.from(_mockRecords);
  }

  Future<DailyAttendanceRecord> updateAttendance(String id, String status, String? notes) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockRecords.indexWhere((r) => r.id == id);
    if (index != -1) {
      final updated = _mockRecords[index].copyWith(
        status: status,
        notes: notes,
        checkInTime: status == 'present' || status == 'late' ? DateTime.now() : null,
        recordedBy: 'Admin',
      );
      _mockRecords[index] = updated;
      return updated;
    }
    throw Exception('Record not found');
  }

  Future<AttendanceSummary> getAttendanceSummary(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 400));
    int present = _mockRecords.where((r) => r.status == 'present').length;
    int absent = _mockRecords.where((r) => r.status == 'absent').length;
    int lateCount = _mockRecords.where((r) => r.status == 'late').length;
    int excused = _mockRecords.where((r) => r.status == 'excused').length;
    return AttendanceSummary(
      totalStudents: _mockRecords.length,
      present: present,
      absent: absent,
      late: lateCount,
      excused: excused,
    );
  }

  Future<AttendanceAnalytics> getAttendanceAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const AttendanceAnalytics(
      weeklyTrends: [
        DailyTrend(day: 'Mon', percentage: 95),
        DailyTrend(day: 'Tue', percentage: 92),
        DailyTrend(day: 'Wed', percentage: 88),
        DailyTrend(day: 'Thu', percentage: 94),
        DailyTrend(day: 'Fri', percentage: 90),
      ],
      monthlyAverage: 91.5,
      frequentAbsences: [
        StudentAbsenceAlert(studentId: 'S002', studentName: 'Bob Williams', absenceCount: 4),
        StudentAbsenceAlert(studentId: 'S012', studentName: 'Jane Doe', absenceCount: 3),
      ],
    );
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository();
});
