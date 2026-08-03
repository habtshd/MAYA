import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/grades/data/models/grade_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_grades_data.dart';

final gradesRepositoryProvider = Provider<GradesRepository>((ref) {
  return GradesRepository();
});

class GradesRepository {
  GradesRepository();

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

  Future<List<GradeEntryModel>> getGrades(
      {String? classFilter, String? termFilter, String? yearFilter}) async {
    try {
      final data = await _getRawData('grades_entries', mockGradesList);
      var results = data.map((x) => GradeEntryModel.fromJson(x)).toList();

      if (classFilter != null && classFilter != 'All Classes') {
        results = results.where((g) => g.classId == classFilter).toList();
      }
      return results;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<AssessmentModel>> getAssessments() async {
    try {
      final data = await _getRawData('grades_assessments', mockAssessmentsList);
      return data.map((x) => AssessmentModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<GradeSummary> getSummary() async {
    // Derived logically or mocked
    return const GradeSummary(
      totalStudents: 124,
      averageGrade: 84.5,
      highestGrade: 98.0,
      lowestGrade: 65.0,
      pendingAssessments: 3,
    );
  }

  Future<GradeAnalytics> getAnalytics() async {
    // Derived logically or mocked
    return const GradeAnalytics(
      gradeDistribution: [
        DistributionPoint(gradeLabel: 'A', count: 45),
        DistributionPoint(gradeLabel: 'B', count: 50),
        DistributionPoint(gradeLabel: 'C', count: 20),
        DistributionPoint(gradeLabel: 'D', count: 7),
        DistributionPoint(gradeLabel: 'F', count: 2),
      ],
      averageTrend: [
        TrendPoint(period: 'Term 1', average: 81.0),
        TrendPoint(period: 'Term 2', average: 83.5),
        TrendPoint(period: 'Term 3', average: 84.5),
      ],
      topPerformers: ['Bob Williams', 'Alice Johnson', 'Eva Green'],
      needsSupport: ['Charlie Brown', 'Frank Ocean'],
    );
  }

  Future<void> updateGrade(
      String id, double newScore, String newStatus, String? feedback) async {
    try {
      final grades = await _getRawData('grades_entries', mockGradesList);
      final index = grades.indexWhere((g) => g['id'] == id);
      if (index != -1) {
        grades[index]['score'] = newScore;
        grades[index]['status'] = newStatus;
        if (feedback != null) {
          grades[index]['feedback'] = feedback;
        }
        await _saveRawData('grades_entries', grades);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<AssessmentModel> createAssessment(AssessmentModel assessment) async {
    try {
      final assessments =
          await _getRawData('grades_assessments', mockAssessmentsList);

      final newAssessment = assessment.toJson();
      newAssessment['id'] = 'AS-${DateTime.now().millisecondsSinceEpoch}';

      assessments.add(newAssessment);
      await _saveRawData('grades_assessments', assessments);

      return AssessmentModel.fromJson(newAssessment);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
