import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/failure.dart';
import '../models/support_model.dart';

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return SupportRepository(dio);
});

class SupportRepository {
  final Dio _dio;

  SupportRepository(this._dio);

  Future<List<SupportCase>> getSupportCases({
    String? status,
    String? priority,
  }) async {
    try {
      final response = await _dio.get('/support', queryParameters: {
        if (status != null && status != 'All Statuses') 'status': status,
        if (priority != null && priority != 'All Priorities') 'priority': priority,
      });
      return (response.data as List)
          .map((e) => SupportCase.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<SupportCase> createCase({
    required String studentName,
    required String studentId,
    required String grade,
    required String supportType,
    required String priority,
    required String description,
    required String assignedTo,
    DateTime? nextFollowUp,
  }) async {
    try {
      final response = await _dio.post('/support', data: {
        'studentName': studentName,
        'studentId': studentId,
        'grade': grade,
        'supportType': supportType,
        'priority': priority,
        'description': description,
        'assignedTo': assignedTo,
        if (nextFollowUp != null) 'nextFollowUp': nextFollowUp.toIso8601String(),
      });
      return SupportCase.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateCaseStatus(String id, String status) async {
    try {
      await _dio.patch('/support/$id', data: {'status': status});
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addNote(String id, String content, String author) async {
    try {
      await _dio.post('/support/$id/notes', data: {
        'content': content,
        'author': author,
      });
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
