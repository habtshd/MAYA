import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/student_model.dart';
import '../../../../core/error/failure.dart';

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return StudentRepository(dio);
});

class StudentRepository {
  final Dio _dio;

  StudentRepository(this._dio);

  Future<List<Student>> getStudents() async {
    try {
      final response = await _dio.get('/students');
      return (response.data as List).map((x) => Student.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<StudentDetails> getStudentDetails(String id) async {
    try {
      final response = await _dio.get('/students/$id');
      return StudentDetails.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const Failure(message: 'Student not found');
      }
      throw Failure(message: e.message ?? 'Network error');
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
