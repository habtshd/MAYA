import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/teachers/data/models/teacher_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_data.dart';

final teacherRepositoryProvider = Provider<TeacherRepository>((ref) {
  return TeacherRepository();
});

class TeacherRepository {
  TeacherRepository();

  Future<List<Map<String, dynamic>>> _getRawTeachers() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('teachers_data');
    if (raw == null) {
      await prefs.setString('teachers_data', jsonEncode(mockTeachersList));
      raw = prefs.getString('teachers_data');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawTeachers(List<Map<String, dynamic>> teachers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('teachers_data', jsonEncode(teachers));
  }

  Future<List<Teacher>> getTeachers() async {
    try {
      final data = await _getRawTeachers();
      return data.map((x) => Teacher.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<TeacherDetails> getTeacherDetails(String id) async {
    try {
      final data = await _getRawTeachers();
      final teacher = data.firstWhere((t) => t['id'] == id,
          orElse: () => throw const Failure(message: 'Teacher not found'));

      return TeacherDetails.fromJson({
        ...teacher,
        'bio': 'Experienced educator with a passion for teaching.',
        'education': ['B.Ed in Education', 'M.Sc in Applied Sciences'],
        'certifications': ['Advanced First Aid', 'Digital Learning Certified'],
        'languages': ['English', 'Spanish'],
      });
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  Future<Teacher> addTeacher(Map<String, dynamic> teacherData) async {
    try {
      final teachers = await _getRawTeachers();

      if (!teacherData.containsKey('id') ||
          teacherData['id'].toString().isEmpty) {
        teacherData['id'] =
            'MIS-T-${(teachers.length + 1).toString().padLeft(3, '0')}';
      }

      teachers.add(teacherData);
      await _saveRawTeachers(teachers);

      return Teacher.fromJson(teacherData);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
