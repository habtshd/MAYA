import '../models/teacher_model.dart';
import '../../../../core/network/mock_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final teacherRepositoryProvider = Provider((ref) => TeacherRepository());

class TeacherRepository {
  Future<List<Teacher>> getTeachers() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final mockData = generateTeachers(50);
    return mockData.map((data) => Teacher.fromJson(data)).toList();
  }

  Future<TeacherDetails> getTeacherDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final mockData = generateTeacherDetails(id);
    return TeacherDetails.fromJson(mockData);
  }

  Future<void> addTeacher(Map<String, dynamic> teacherData) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
