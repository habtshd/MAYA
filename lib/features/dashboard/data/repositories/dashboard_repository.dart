import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';
import '../../../../core/error/failure.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return DashboardRepository(dio);
});

class DashboardRepository {
  final Dio _dio;

  DashboardRepository(this._dio);

  Future<DashboardData> getDashboardData() async {
    try {
      final response = await _dio.get('/dashboard');
      return DashboardData.fromJson(response.data);
    } on DioException catch (e) {
      throw Failure(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
