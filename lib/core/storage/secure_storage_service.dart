import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService(const FlutterSecureStorage());
});

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  Future<void> writeToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  Future<String?> readToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }

  Future<void> writeRole(String role) async {
    await _storage.write(key: 'user_role', value: role);
  }

  Future<String?> readRole() async {
    return await _storage.read(key: 'user_role');
  }

  Future<void> deleteRole() async {
    await _storage.delete(key: 'user_role');
  }

  Future<void> writeTenantId(String tenantId) async {
    await _storage.write(key: 'tenant_id', value: tenantId);
  }

  Future<String?> readTenantId() async {
    return await _storage.read(key: 'tenant_id');
  }

  Future<void> deleteTenantId() async {
    await _storage.delete(key: 'tenant_id');
  }
}
