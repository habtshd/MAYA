import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/timetable_model.dart';
import '../../../../core/error/failure.dart';

final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return TimetableRepository(dio);
});

class TimetableRepository {
  final Dio _dio;

  TimetableRepository(this._dio);

  Future<List<TimetableSession>> getTimetable() async {
    try {
      final response = await _dio.get('/timetable');
      return (response.data as List).map((x) => TimetableSession.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<TimetableSession> createSession(TimetableSession session) async {
    try {
      final response = await _dio.post('/timetable', data: session.toJson());
      return TimetableSession.fromJson(response.data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
