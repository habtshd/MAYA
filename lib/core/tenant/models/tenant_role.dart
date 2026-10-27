class TenantRole {
  static const String superAdmin = 'super_admin';
  static const String schoolAdmin = 'admin';
  static const String principal = 'principal';
  static const String teacher = 'teacher';
  static const String student = 'student';
  static const String parent = 'parent';
  static const String accountant = 'accountant';
  static const String staff = 'staff';

  static const List<String> allRoles = [
    superAdmin,
    schoolAdmin,
    principal,
    teacher,
    student,
    parent,
    accountant,
    staff,
  ];

  static String getLabel(String role) {
    switch (role.toLowerCase()) {
      case superAdmin:
        return 'Super Admin';
      case schoolAdmin:
        return 'School Admin';
      case principal:
        return 'Principal';
      case teacher:
        return 'Teacher';
      case student:
        return 'Student';
      case parent:
        return 'Parent';
      case accountant:
        return 'Accountant';
      case staff:
        return 'Staff';
      default:
        return role;
    }
  }

  static bool isPlatformAdmin(String role) {
    return role == superAdmin;
  }

  static bool isSchoolAdmin(String role) {
    return role == superAdmin || role == schoolAdmin || role == principal;
  }
}

class TenantPermission {
  static const String manageOrganizations = 'org:manage';
  static const String viewOrganization = 'org:view';
  static const String editBranding = 'branding:edit';
  static const String editModules = 'modules:edit';
  static const String manageUsers = 'users:manage';
  static const String viewAcademics = 'academics:view';
  static const String editAcademics = 'academics:edit';
  static const String viewFinance = 'finance:view';
  static const String editFinance = 'finance:edit';
  static const String manageFacility = 'facility:manage';

  static List<String> defaultPermissionsForRole(String role) {
    switch (role.toLowerCase()) {
      case TenantRole.superAdmin:
        return [
          manageOrganizations,
          viewOrganization,
          editBranding,
          editModules,
          manageUsers,
          viewAcademics,
          editAcademics,
          viewFinance,
          editFinance,
          manageFacility,
        ];
      case TenantRole.schoolAdmin:
      case TenantRole.principal:
        return [
          viewOrganization,
          editBranding,
          editModules,
          manageUsers,
          viewAcademics,
          editAcademics,
          viewFinance,
          editFinance,
          manageFacility,
        ];
      case TenantRole.teacher:
        return [viewOrganization, viewAcademics, editAcademics];
      case TenantRole.accountant:
        return [viewOrganization, viewFinance, editFinance];
      case TenantRole.student:
      case TenantRole.parent:
      case TenantRole.staff:
      default:
        return [viewOrganization];
    }
  }
}
