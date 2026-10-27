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
      if (email.contains('superadmin')) {
        role = 'super_admin';
      } else if (email.contains('principal')) {
        role = 'principal';
      } else if (email.contains('teacher')) {
        role = 'teacher';
      } else if (email.contains('parent')) {
        role = 'parent';
      } else if (email.contains('student')) {
        role = 'student';
      } else if (email.contains('accountant')) {
        role = 'accountant';
      }

      // Detect tenant from email domain if specified (e.g. admin@brightside.edu)
      String organizationId = 'org-maya-default';
      if (email.contains('brightside')) {
        organizationId = 'org-brightside-002';
      } else if (email.contains('oakwood')) {
        organizationId = 'org-oakwood-003';
      }

      final user = UserModel(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@')[0].replaceAll('.', ' '),
        email: email,
        role: role,
        organizationId: organizationId,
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
