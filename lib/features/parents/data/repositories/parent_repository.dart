import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/parent_model.dart';
import '../../../../core/error/failure.dart';

final parentRepositoryProvider = Provider<ParentRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return ParentRepository(dio);
});

class ParentRepository {
  final Dio _dio;

  ParentRepository(this._dio);

  Future<List<ParentModel>> getParents() async {
    try {
      final response = await _dio.get('/parents');
      return (response.data as List).map((x) => ParentModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<ParentModel> createParent(ParentModel parent) async {
    try {
      final response = await _dio.post('/parents', data: parent.toJson());
      return ParentModel.fromJson(response.data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
