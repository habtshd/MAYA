import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/transport_model.dart';
import '../../../../core/error/failure.dart';

final transportRepositoryProvider = Provider<TransportRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return TransportRepository(dio);
});

class TransportRepository {
  final Dio _dio;

  TransportRepository(this._dio);

  Future<List<TransportRoute>> getRoutes() async {
    try {
      final response = await _dio.get('/transport');
      return (response.data as List).map((x) => TransportRoute.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<TransportRoute> createRoute(TransportRoute route) async {
    try {
      final response = await _dio.post('/transport', data: route.toJson());
      return TransportRoute.fromJson(response.data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
