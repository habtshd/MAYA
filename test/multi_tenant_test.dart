import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/models/tenant_role.dart';
import 'package:maya_flutter/core/tenant/services/organization_service.dart';
import 'package:maya_flutter/core/tenant/services/branding_service.dart';
import 'package:maya_flutter/core/tenant/services/feature_service.dart';
import 'package:maya_flutter/core/tenant/services/permission_service.dart';
import 'package:maya_flutter/shared/features/auth/data/models/user_model.dart';
import 'package:maya_flutter/portal/student/data/models/student_model.dart';
import 'package:maya_flutter/portal/teacher/data/models/teacher_model.dart';
import 'package:maya_flutter/portal/admin/payment/payments/data/models/payment_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Requirement 1 & 2: Organization & Maya Default Configuration', () {
    test('Default tenant is Maya International School with bronze branding', () {
      const maya = Organization.defaultMaya;

      expect(maya.id, equals('org-maya-default'));
      expect(maya.name, equals('Maya International School'));
      expect(maya.schoolType, equals('international_school'));
      expect(maya.status, equals('active'));
      expect(maya.isActive, isTrue);

      // Verify branding colors
      expect(maya.branding.primaryColorHex, equals('#CD7F32'));
      expect(maya.branding.secondaryColorHex, equals('#1B4332'));
      expect(maya.branding.accentColorHex, equals('#E58D52'));
      expect(maya.branding.primaryColor, equals(const Color(0xFFCD7F32)));

      // Verify all features are enabled by default for backward compatibility
      expect(maya.features.students, isTrue);
      expect(maya.features.teachers, isTrue);
      expect(maya.features.library, isTrue);
      expect(maya.features.transportation, isTrue);
      expect(maya.features.payments, isTrue);
    });

    test('Organization JSON serialization preserves all attributes', () {
      const org = Organization.defaultMaya;
      final json = org.toJson();
      final revived = Organization.fromJson(json);

      expect(revived.id, equals(org.id));
      expect(revived.name, equals(org.name));
      expect(revived.branding.primaryColorHex, equals(org.branding.primaryColorHex));
      expect(revived.features.library, equals(org.features.library));
    });
  });

  group('Requirement 3: Branding & Dynamic Theming', () {
    test('BrandingService generates valid ThemeData and MayaColors extension', () {
      final brandingService = BrandingService();
      const customBranding = BrandingConfig(
        primaryColorHex: '#0284C7',
        secondaryColorHex: '#0F172A',
        accentColorHex: '#38BDF8',
      );

      final lightTheme = brandingService.buildLightTheme(customBranding);
      final darkTheme = brandingService.buildDarkTheme(customBranding);

      expect(lightTheme.useMaterial3, isTrue);
      expect(darkTheme.useMaterial3, isTrue);
      expect(lightTheme.colorScheme.primary, equals(const Color(0xFF0284C7)));
      expect(lightTheme.colorScheme.secondary, equals(const Color(0xFF0F172A)));
    });
  });

  group('Requirement 4: Feature / Module Configuration', () {
    test('FeatureService correctly evaluates enabled and disabled modules', () {
      final featureService = FeatureService();

      const partialFeatures = FeatureConfig(
        students: true,
        teachers: true,
        attendance: true,
        assignments: true,
        exams: true,
        fees: true,
        library: false,
        transportation: false,
      );

      expect(featureService.isModuleEnabled(partialFeatures, 'students'), isTrue);
      expect(featureService.isModuleEnabled(partialFeatures, 'teachers'), isTrue);
      expect(featureService.isModuleEnabled(partialFeatures, 'attendance'), isTrue);
      expect(featureService.isModuleEnabled(partialFeatures, 'library'), isFalse);
      expect(featureService.isModuleEnabled(partialFeatures, 'transportation'), isFalse);
      expect(featureService.isRouteAllowed(partialFeatures, '/library'), isFalse);
      expect(featureService.isRouteAllowed(partialFeatures, '/transport'), isFalse);
      expect(featureService.isRouteAllowed(partialFeatures, '/students'), isTrue);
    });
  });

  group('Requirement 5: Tenant Data Isolation', () {
    test('Student model contains organizationId and defaults to Maya', () {
      final student = Student(
        id: 's-101',
        firstName: 'Alex',
        lastName: 'Morgan',
        preferredName: 'Alex',
        fullName: 'Alex Morgan',
        initials: 'AM',
        avatarUrl: '',
        grade: 'Grade 10',
        section: 'A',
        homeroom: 'Room 201',
        nationality: 'American',
        languages: ['English'],
        gender: 'Female',
        dob: '2010-05-12',
        age: 16,
        enrolled: '2023-09-01',
        admissionDate: '2023-09-01',
        status: 'active',
        academicYear: '2025/26',
        attendanceRate: 98,
        gpa: 3.9,
        paymentStatus: 'paid',
        outstanding: 0.0,
        supportPlan: false,
        guardians: [],
        email: 'alex@example.com',
        address: '123 Pine St',
        previousSchool: 'Lincoln Middle',
      );

      expect(student.organizationId, equals('org-maya-default'));

      final studentSchoolB = student.copyWith(organizationId: 'org-brightside-002');
      expect(studentSchoolB.organizationId, equals('org-brightside-002'));
      expect(studentSchoolB.id, equals(student.id));
    });

    test('Teacher and PaymentTransaction models enforce organizationId', () {
      final teacher = Teacher(
        id: 't-101',
        firstName: 'John',
        lastName: 'Doe',
        preferredName: 'John',
        fullName: 'John Doe',
        initials: 'JD',
        avatarUrl: '',
        email: 'john@example.com',
        phone: '1234567890',
        jobTitle: 'Math Teacher',
        department: 'STEM',
        employmentStatus: 'Full-time',
        availability: 'Available',
        status: 'active',
        dateJoined: '2021-08-01',
        workLocation: 'Main Campus',
        subjectsTaught: ['Mathematics'],
        gradeLevels: ['Grade 9', 'Grade 10'],
        teachingLoadHours: 20,
        assignedClassesCount: 4,
      );

      expect(teacher.organizationId, equals('org-maya-default'));

      final payment = PaymentTransaction(
        id: 'pay-001',
        invoiceNumber: 'INV-2026-001',
        studentId: 's-101',
        studentName: 'Alex Morgan',
        parentName: 'David Morgan',
        description: 'Semester 2 Tuition',
        amount: 2500.0,
        currency: 'USD',
        paymentMethod: 'Bank Transfer',
        paymentDate: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: 'Paid',
      );

      expect(payment.organizationId, equals('org-maya-default'));
    });
  });

  group('Requirement 6 & 14: User and Role System with Permission Isolation', () {
    test('UserModel supports multi-tenant roles, organization ID, and RBAC', () {
      final superAdmin = UserModel(
        id: 'u-super',
        email: 'superadmin@schools.org',
        name: 'Super Admin',
        role: TenantRole.superAdmin,
        organizationId: 'org-maya-default',
      );

      final schoolAdmin = UserModel(
        id: 'u-admin-brightside',
        email: 'admin@brightside.edu',
        name: 'Brightside Admin',
        role: TenantRole.schoolAdmin,
        organizationId: 'org-brightside-002',
        permissions: TenantPermission.defaultPermissionsForRole(TenantRole.schoolAdmin),
      );

      final teacher = UserModel(
        id: 'u-teacher-maya',
        email: 'teacher@mayaschool.edu',
        name: 'Maya Teacher',
        role: TenantRole.teacher,
        organizationId: 'org-maya-default',
        permissions: TenantPermission.defaultPermissionsForRole(TenantRole.teacher),
      );

      final permissionService = PermissionService();

      // Super Admin can access any tenant
      expect(permissionService.canAccessTenant(superAdmin, 'org-maya-default'), isTrue);
      expect(permissionService.canAccessTenant(superAdmin, 'org-brightside-002'), isTrue);
      expect(permissionService.canManageTenants(superAdmin), isTrue);

      // School Admin can ONLY access their own tenant
      expect(permissionService.canAccessTenant(schoolAdmin, 'org-brightside-002'), isTrue);
      expect(permissionService.canAccessTenant(schoolAdmin, 'org-maya-default'), isFalse);
      expect(permissionService.canManageTenants(schoolAdmin), isFalse);

      // Teacher can ONLY access their own tenant and has restricted permissions
      expect(permissionService.canAccessTenant(teacher, 'org-maya-default'), isTrue);
      expect(permissionService.canAccessTenant(teacher, 'org-brightside-002'), isFalse);
      expect(permissionService.hasPermission(teacher, TenantPermission.manageUsers), isFalse);
      expect(permissionService.hasPermission(teacher, TenantPermission.viewAcademics), isTrue);
    });
  });

  group('Requirement 9 & 15: Client Onboarding without Code Duplication', () {
    test('Creating a second school dynamically onboards a new client institution', () async {
      final orgService = OrganizationService();
      await orgService.ensureInitialized();

      final initialOrgs = await orgService.getAllOrganizations();
      final initialCount = initialOrgs.length;

      // Onboard a new school
      final newSchool = await orgService.createOrganization(
        name: 'Alpine International School',
        schoolType: 'international_school',
        primaryColor: '#059669',
        secondaryColor: '#064E3B',
        accentColor: '#34D399',
        currency: 'EUR',
        features: const FeatureConfig(
          hostel: true,
          transportation: false,
          library: true,
        ),
        actorId: 'admin-01',
        actorName: 'Platform Administrator',
      );

      expect(newSchool.name, equals('Alpine International School'));
      expect(newSchool.branding.primaryColorHex, equals('#059669'));
      expect(newSchool.features.transportation, isFalse);
      expect(newSchool.features.hostel, isTrue);

      final updatedOrgs = await orgService.getAllOrganizations();
      expect(updatedOrgs.length, equals(initialCount + 1));

      // Verify audit trail logged this action
      final auditLogs = orgService.getAuditLogs(organizationId: newSchool.id);
      expect(auditLogs, isNotEmpty);
      expect(auditLogs.first.action, equals('ORGANIZATION_CREATED'));
    });
  });
}
