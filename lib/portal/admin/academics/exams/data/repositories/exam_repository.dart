import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/admin/academics/exams/data/models/exam_model.dart';
import 'package:maya_flutter/core/network/mock_exam_data.dart';

class ExamRepository {
  static const String _examsKey = 'exams_data';
  static const String _schedulesKey = 'exam_schedules_data';

  Future<List<ExamModel>> getExams() async {
    final data = await _getRawExamData();
    return data.map((e) => ExamModel.fromJson(e)).toList();
  }

  Future<List<ExamScheduleModel>> getSchedules() async {
    final data = await _getRawScheduleData();
    return data.map((e) => ExamScheduleModel.fromJson(e)).toList();
  }

  Future<void> addExam(ExamModel exam) async {
    final data = await _getRawExamData();
    data.add(exam.toJson());
    await _saveRawExamData(data);
  }

  Future<void> updateExam(ExamModel exam) async {
    final data = await _getRawExamData();
    final index = data.indexWhere((e) => e['id'] == exam.id);
    if (index != -1) {
      data[index] = exam.toJson();
      await _saveRawExamData(data);
    }
  }

  Future<void> addSchedule(ExamScheduleModel schedule) async {
    final data = await _getRawScheduleData();
    data.add(schedule.toJson());
    await _saveRawScheduleData(data);
  }

  // --- Local Persistence Helpers ---
  Future<List<Map<String, dynamic>>> _getRawExamData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_examsKey);
    if (jsonStr == null) {
      final initialData = MockExamData.mockExams;
      await _saveRawExamData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawExamData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_examsKey, jsonEncode(data));
  }

  Future<List<Map<String, dynamic>>> _getRawScheduleData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_schedulesKey);
    if (jsonStr == null) {
      final initialData = MockExamData.mockSchedules;
      await _saveRawScheduleData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawScheduleData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_schedulesKey, jsonEncode(data));
  }
}
