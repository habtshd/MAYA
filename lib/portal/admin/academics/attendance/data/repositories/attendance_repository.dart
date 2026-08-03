import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/data/models/attendance_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_attendance_data.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository();
});

class AttendanceRepository {
  AttendanceRepository();

  Future<List<Map<String, dynamic>>> _getRawData(
      String key, List<Map<String, dynamic>> mockSeed) async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(mockSeed));
      raw = prefs.getString(key);
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(String key, List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Future<List<DailyAttendanceRecord>> getAttendanceRecords(DateTime date,
      {String? classFilter}) async {
    try {
      final data =
          await _getRawData('attendance_records', mockAttendanceRecordsList);

      var results = data.map((x) => DailyAttendanceRecord.fromJson(x)).toList();
      if (classFilter != null &&
          classFilter.isNotEmpty &&
          classFilter != 'All Classes') {
        results = results.where((r) => r.grade == classFilter).toList();
      }
      return results;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<DailyAttendanceRecord> updateAttendance(
      String id, String status, String? notes) async {
    try {
      final records =
          await _getRawData('attendance_records', mockAttendanceRecordsList);

      final index = records.indexWhere((r) => r['id'] == id);
      if (index != -1) {
        records[index]['status'] = status;
        if (notes != null) {
          records[index]['notes'] = notes;
        }
        await _saveRawData('attendance_records', records);
        return DailyAttendanceRecord.fromJson(records[index]);
      }
      throw const Failure(message: 'Record not found');
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<AttendanceSummary> getAttendanceSummary(DateTime date) async {
    try {
      final records = await getAttendanceRecords(date);
      int present = records.where((r) => r.status == 'present').length;
      int absent = records.where((r) => r.status == 'absent').length;
      int lateCount = records.where((r) => r.status == 'late').length;
      int excused = records.where((r) => r.status == 'excused').length;
      return AttendanceSummary(
        totalStudents: records.length,
        present: present,
        absent: absent,
        late: lateCount,
        excused: excused,
      );
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<AttendanceAnalytics> getAttendanceAnalytics() async {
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
        StudentAbsenceAlert(
            studentId: 'S002', studentName: 'Bob Williams', absenceCount: 4),
        StudentAbsenceAlert(
            studentId: 'S012', studentName: 'Jane Doe', absenceCount: 3),
      ],
    );
  }
}
