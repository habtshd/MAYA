import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/data/models/academic_models.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_academics_data.dart';

final academicsRepositoryProvider = Provider<AcademicsRepository>((ref) {
  return AcademicsRepository();
});

class AcademicsRepository {
  AcademicsRepository();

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

  Future<List<AcademicYear>> getAcademicYears() async {
    try {
      final data = await _getRawData('academics_years', mockAcademicYears);
      return data.map((x) => AcademicYear.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addAcademicYear(AcademicYear year) async {
    try {
      final data = await _getRawData('academics_years', mockAcademicYears);
      data.add(year.toJson());
      await _saveRawData('academics_years', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<AcademicTerm>> getTerms(String yearId) async {
    try {
      final data = await _getRawData('academics_terms', mockAcademicTerms);
      return data
          .where((t) => t['yearId'] == yearId)
          .map((x) => AcademicTerm.fromJson(x))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addTerm(AcademicTerm term) async {
    try {
      final data = await _getRawData('academics_terms', mockAcademicTerms);
      data.add(term.toJson());
      await _saveRawData('academics_terms', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<CurriculumModel>> getCurricula(String yearId) async {
    try {
      final data = await _getRawData('academics_curricula', mockCurricula);
      return data.map((x) => CurriculumModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addCurriculum(CurriculumModel curriculum) async {
    try {
      final data = await _getRawData('academics_curricula', mockCurricula);
      data.add(curriculum.toJson());
      await _saveRawData('academics_curricula', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<GradeLevelModel>> getGradeLevels(String yearId) async {
    try {
      final data = await _getRawData('academics_grade_levels', mockGradeLevels);
      return data.map((x) => GradeLevelModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addGradeLevel(GradeLevelModel grade) async {
    try {
      final data = await _getRawData('academics_grade_levels', mockGradeLevels);
      data.add(grade.toJson());
      await _saveRawData('academics_grade_levels', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<AcademicSubject>> getSubjects(String yearId) async {
    try {
      final data =
          await _getRawData('academics_subjects', mockAcademicSubjects);
      return data.map((x) => AcademicSubject.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addSubject(AcademicSubject subject) async {
    try {
      final data =
          await _getRawData('academics_subjects', mockAcademicSubjects);
      data.add(subject.toJson());
      await _saveRawData('academics_subjects', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<AcademicAssessment>> getAssessments(
      String yearId, String termId) async {
    try {
      final data =
          await _getRawData('academics_assessments', mockAcademicAssessments);
      return data.map((x) => AcademicAssessment.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addAssessment(AcademicAssessment assessment) async {
    try {
      final data =
          await _getRawData('academics_assessments', mockAcademicAssessments);
      data.add(assessment.toJson());
      await _saveRawData('academics_assessments', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<GradingScale>> getGradingScales() async {
    try {
      final data =
          await _getRawData('academics_grading_scales', mockGradingScales);
      return data.map((x) => GradingScale.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addGradingScale(GradingScale scale) async {
    try {
      final data =
          await _getRawData('academics_grading_scales', mockGradingScales);
      data.add(scale.toJson());
      await _saveRawData('academics_grading_scales', data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<SubjectPerformance>> getPerformance(
      String yearId, String termId) async {
    try {
      final data =
          await _getRawData('academics_performance', mockSubjectPerformance);
      return data.map((x) => SubjectPerformance.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
