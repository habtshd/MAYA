import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_data.dart';

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepository();
});

class StudentRepository {
  StudentRepository();

  Future<List<Map<String, dynamic>>> _getRawStudents() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('students_data');
    if (raw == null) {
      await prefs.setString('students_data', jsonEncode(mockStudentsList));
      raw = prefs.getString('students_data');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawStudents(List<Map<String, dynamic>> students) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('students_data', jsonEncode(students));
  }

  Future<List<Student>> getStudents() async {
    try {
      final data = await _getRawStudents();
      return data.map((x) => Student.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<StudentDetails> getStudentDetails(String id) async {
    try {
      final data = await _getRawStudents();
      final studentMap = data.firstWhere((s) => s['id'] == id,
          orElse: () => throw const Failure(message: 'Student not found'));

      // Since mock details (grades, etc.) are complex, we'll construct a mock StudentDetails around the persistent student data
      final student = Student.fromJson(studentMap);

      return StudentDetails(
        student: student,
        grades: [],
        payments: [],
        attendanceRecords: [],
        behaviorIncidents: [],
        supportPlans: [],
        medicalAlerts: [],
        sessions: [],
        documents: [],
        timeline: [],
        communications: [],
        reports: [],
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  Future<Student> createStudent(Map<String, dynamic> data) async {
    try {
      final students = await _getRawStudents();
      data['id'] =
          'MY${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
      students.add(data);
      await _saveRawStudents(students);
      return Student.fromJson(data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateStudent(String id, Map<String, dynamic> data) async {
    try {
      final students = await _getRawStudents();
      final index = students.indexWhere((s) => s['id'] == id);
      if (index != -1) {
        students[index] = {...students[index], ...data};
        await _saveRawStudents(students);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
