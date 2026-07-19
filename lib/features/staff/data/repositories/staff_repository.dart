import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/staff_model.dart';
import '../../../../core/error/failure.dart';

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return StaffRepository(dio);
});

class StaffRepository {
  final Dio _dio;

  StaffRepository(this._dio);

  Future<List<StaffModel>> getStaffList() async {
    try {
      final response = await _dio.get('/staff');
      return (response.data as List).map((x) => StaffModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<StaffModel> createStaff(StaffModel staff) async {
    try {
      final response = await _dio.post('/staff', data: staff.toJson());
      return StaffModel.fromJson(response.data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
