import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/network/api_client.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/portal/pages/admin/reports/data/models/report_model.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return ReportsRepository(dio);
});

class ReportsRepository {
  final Dio _dio;

  ReportsRepository(this._dio);

  Future<List<ReportModel>> getReports({
    String? type,
    String? status,
    String? grade,
  }) async {
    try {
      final response = await _dio.get('/reports', queryParameters: {
        if (type != null && type != 'All') 'type': type,
        if (status != null && status != 'All Statuses') 'status': status,
        if (grade != null && grade != 'All Grades') 'grade': grade,
      });
      return (response.data as List)
          .map((e) => ReportModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<ReportModel> generateReport({
    required String type,
    required String grade,
    required String title,
  }) async {
    try {
      final response = await _dio.post('/reports/generate', data: {
        'type': type,
        'grade': grade,
        'title': title,
      });
      return ReportModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
