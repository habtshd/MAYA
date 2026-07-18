import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import '../../../../core/error/failure.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return AuthRepository(dio);
});

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<({String token, UserModel user})> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

      return (token: token, user: user);
    } on DioException catch (e) {
      if (e.response != null && e.response?.statusCode == 401) {
        throw const Failure(message: 'Invalid email or password', statusCode: 401);
      }
      throw Failure(message: e.message ?? 'Network error occurred');
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      // Ignore errors on logout
    }
  }
}
