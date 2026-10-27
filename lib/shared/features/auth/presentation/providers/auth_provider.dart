import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/storage/secure_storage_service.dart';
import 'package:maya_flutter/shared/features/auth/data/repositories/auth_repository.dart';
import 'package:maya_flutter/shared/features/auth/data/models/user_model.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final UserModel? user;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    UserModel? user,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error, // Clear error if null is passed
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SecureStorageService _storage;
  final AuthRepository _repository;

  AuthNotifier(this._storage, this._repository) : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    state = state.copyWith(isLoading: true);
    final token = await _storage.readToken();
    final role = await _storage.readRole();
    final tenantId = await _storage.readTenantId() ?? 'org-maya-default';
    if (token != null && role != null) {
      // Create a dummy user from stored data to satisfy session until a /me endpoint is hit
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: UserModel(
          id: '',
          email: '',
          role: role,
          name: 'Restored User',
          organizationId: tenantId,
        ),
      );
    } else {
      state = state.copyWith(isLoading: false, isAuthenticated: false);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.login(email, password);
      
      await _storage.writeToken(result.token);
      await _storage.writeRole(result.user.role);
      await _storage.writeTenantId(result.user.organizationId);
      
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: result.user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        error: e.toString(),
      );
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _repository.logout();
    await _storage.deleteToken();
    await _storage.deleteRole();
    state = const AuthState(isLoading: false, isAuthenticated: false, user: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(storage, repository);
});
