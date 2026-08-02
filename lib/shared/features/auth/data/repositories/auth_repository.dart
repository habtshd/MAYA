import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/auth/data/models/user_model.dart';
import 'package:maya_flutter/core/error/failure.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthRepository {
  AuthRepository();

  Future<({String token, UserModel user})> login(String email, String password) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate network

      // Simple mock logic for local testing without Dio intercepts
      if (email.isEmpty || password.isEmpty) {
        throw const Failure(message: 'Email and password are required', statusCode: 401);
      }
      
      // Determine role from email for testing
      String role = 'admin';
      if (email.contains('teacher')) role = 'teacher';
      if (email.contains('parent')) role = 'parent';
      if (email.contains('student')) role = 'student';

      final user = UserModel(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@')[0].replaceAll('.', ' '),
        email: email,
        role: role,
      );

      final token = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';

      return (token: token, user: user);
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
