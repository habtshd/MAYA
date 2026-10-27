import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/auth/data/models/user_model.dart';
import 'package:maya_flutter/core/tenant/models/tenant_role.dart';

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

class PermissionService {
  bool canAccessTenant(UserModel? user, String targetTenantId) {
    if (user == null) return false;
    if (user.isSuperAdmin) return true;
    return user.organizationId == targetTenantId;
  }

  bool canManageTenants(UserModel? user) {
    if (user == null) return false;
    return user.role == TenantRole.superAdmin;
  }

  bool canEditSchoolSettings(UserModel? user, String tenantId) {
    if (user == null) return false;
    if (user.isSuperAdmin) return true;
    return user.isSchoolAdmin && user.organizationId == tenantId;
  }

  bool hasPermission(UserModel? user, String permission) {
    if (user == null) return false;
    if (user.isSuperAdmin) return true;
    return user.hasPermission(permission);
  }

  bool hasRole(UserModel? user, List<String> allowedRoles) {
    if (user == null) return false;
    if (user.isSuperAdmin) return true;
    return allowedRoles.contains(user.role);
  }
}
