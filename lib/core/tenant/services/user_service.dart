import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/auth/data/models/user_model.dart';
import 'package:maya_flutter/core/tenant/models/tenant_role.dart';

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

class UserService {
  final List<UserModel> _users = [
    // Super Admin (Platform level)
    UserModel(
      id: 'usr-super-admin',
      name: 'Platform Super Admin',
      email: 'superadmin@international-schools.org',
      role: TenantRole.superAdmin,
      organizationId: 'org-maya-default',
      permissions: TenantPermission.defaultPermissionsForRole(TenantRole.superAdmin),
      status: 'active',
    ),
    // Maya School Admin
    UserModel(
      id: 'usr-maya-admin',
      name: 'Maya Principal & Admin',
      email: 'admin@mayaschool.edu',
      role: TenantRole.schoolAdmin,
      organizationId: 'org-maya-default',
      permissions: TenantPermission.defaultPermissionsForRole(TenantRole.schoolAdmin),
      status: 'active',
    ),
    // Maya Teacher
    UserModel(
      id: 'usr-maya-teacher',
      name: 'Sarah Jenkins',
      email: 'teacher@mayaschool.edu',
      role: TenantRole.teacher,
      organizationId: 'org-maya-default',
      permissions: TenantPermission.defaultPermissionsForRole(TenantRole.teacher),
      status: 'active',
    ),
    // Brightside Admin
    UserModel(
      id: 'usr-brightside-admin',
      name: 'Robert Vance',
      email: 'admin@brightside.edu',
      role: TenantRole.schoolAdmin,
      organizationId: 'org-brightside-002',
      permissions: TenantPermission.defaultPermissionsForRole(TenantRole.schoolAdmin),
      status: 'active',
    ),
    // Oakwood Admin
    UserModel(
      id: 'usr-oakwood-admin',
      name: 'Eleanor Sterling',
      email: 'admin@oakwoodacademy.org',
      role: TenantRole.schoolAdmin,
      organizationId: 'org-oakwood-003',
      permissions: TenantPermission.defaultPermissionsForRole(TenantRole.schoolAdmin),
      status: 'active',
    ),
  ];

  List<UserModel> getUsersByTenant(String organizationId) {
    return _users.where((u) => u.organizationId == organizationId).toList();
  }

  UserModel? findByEmail(String email) {
    try {
      return _users.firstWhere((u) => u.email.toLowerCase() == email.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  UserModel createUser({
    required String name,
    required String email,
    required String role,
    required String organizationId,
    List<String>? permissions,
  }) {
    final user = UserModel(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      role: role,
      organizationId: organizationId,
      permissions: permissions ?? TenantPermission.defaultPermissionsForRole(role),
      status: 'active',
    );
    _users.add(user);
    return user;
  }

  void updateUserStatus(String userId, String newStatus) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(status: newStatus);
    }
  }
}
