import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';
import 'package:maya_flutter/shared/features/auth/presentation/screens/login_screen.dart';
import 'package:maya_flutter/shared/features/auth/presentation/screens/unauthorized_screen.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/services/feature_service.dart';
import 'package:maya_flutter/core/tenant/presentation/screens/tenant_management_screen.dart';
import 'package:maya_flutter/core/tenant/presentation/screens/tenant_wizard_screen.dart';
import 'package:maya_flutter/core/tenant/presentation/screens/module_disabled_screen.dart';
import 'package:maya_flutter/portal/admin/home/presentation/screens/admin_dashboard.dart';
import 'package:maya_flutter/shared/features/messaging/presentation/screens/messaging_screen.dart';
import 'package:maya_flutter/shared/features/messaging/presentation/screens/chat_room_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/students_directory.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_profile.dart';
import 'package:maya_flutter/portal/student/presentation/screens/add_student_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_dashboard_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_courses_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_assignments_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_grades_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_profile_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_exams_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_certificates_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_parents_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_teachers_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_canteen_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_hostel_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_library_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_laboratory_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_announcements_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_clubs_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_settings_screen.dart';
import 'package:maya_flutter/portal/student/presentation/screens/student_placeholder_screen.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/teacher_dashboard_screen.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/teacher_classes_screen.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/teacher_assignments_screen.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/teacher_attendance_screen.dart';
import 'package:maya_flutter/portal/parent/presentation/screens/parent_placeholder_screen.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/settings_page.dart';
import 'package:maya_flutter/shared/menu/mobile_more_menu.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/teachers_directory.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/teacher_profile.dart';
import 'package:maya_flutter/portal/teacher/presentation/screens/add_teacher_screen.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/screens/classes_directory_screen.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/screens/class_profile_screen.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/screens/add_class_screen.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/academics_screen.dart';
import 'package:maya_flutter/portal/parent/presentation/screens/parents_directory_screen.dart';
import 'package:maya_flutter/portal/parent/presentation/screens/parent_profile.dart';
import 'package:maya_flutter/portal/parent/presentation/screens/add_parent_screen.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/screens/staff_directory_screen.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/screens/staff_profile_screen.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/screens/add_staff_screen.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/screens/departments_screen.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/screens/leave_management_screen.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/presentation/screens/timetable_screen.dart';
import 'package:maya_flutter/portal/transport/presentation/screens/transport_screen.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/add_academic_item_screen.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_year_wizard.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_term_wizard.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_curriculum_wizard.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_grade_wizard.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_subject_wizard.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_assessment_wizard.dart';
import 'package:maya_flutter/portal/teacher/academics/presentation/screens/wizards/add_grading_scale_wizard.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/screens/attendance_screen.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/screens/student_attendance_detail_screen.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/screens/assignments_screen.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/screens/create_assignment_screen.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/screens/assignment_detail_screen.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/screens/grades_screen.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/screens/grade_entry_screen.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/screens/create_assessment_screen.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/screens/student_grade_detail_screen.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/screens/payments_screen.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/screens/create_invoice_screen.dart';
import 'package:maya_flutter/portal/admin/payment/payments/presentation/screens/payment_detail_screen.dart';
import 'package:maya_flutter/portal/admin/payment/presentation/screens/salaries_screen.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/screens/communications_screen.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/screens/mobile_chat_screen.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/screens/announcements_screen.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/screens/create_announcement_screen.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/screens/announcement_detail_screen.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/screens/calendar_screen.dart';
import 'package:maya_flutter/portal/admin/reports/presentation/screens/reports_screen.dart';
import 'package:maya_flutter/portal/admin/reports/documents/presentation/screens/documents_screen.dart';
import 'package:maya_flutter/portal/admin/service/support/presentation/screens/support_screen.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/screens/maya_ai_screen.dart';
import 'package:maya_flutter/portal/admin/home/notifications/presentation/screens/notifications_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/library_dashboard_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/circulation_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/catalog_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/inventory_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/acquisitions_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/add_book_screen.dart';
import 'package:maya_flutter/portal/librarian/presentation/screens/book_details_screen.dart';
import 'package:maya_flutter/portal/admin/facility/hostel/presentation/screens/hostel_dashboard_screen.dart';
import 'package:maya_flutter/portal/admin/facility/hostel/presentation/screens/hostel_detail_screen.dart';
import 'package:maya_flutter/portal/admin/service/discipline/presentation/screens/discipline_dashboard_screen.dart';
import 'package:maya_flutter/portal/admin/academics/exams/presentation/screens/exams_dashboard_screen.dart';
import 'package:maya_flutter/portal/admin/facility/canteen/presentation/screens/canteen_dashboard_screen.dart';
import 'package:maya_flutter/portal/admin/people/visitors/presentation/screens/visitor_dashboard_screen.dart';
import 'package:maya_flutter/portal/admin/people/visitors/presentation/screens/visitor_check_in_screen.dart';
import 'package:maya_flutter/portal/admin/people/alumni/presentation/screens/alumni_directory_screen.dart';
import 'package:maya_flutter/portal/admin/operations/inventory/presentation/screens/inventory_screen.dart'
    as school_inventory;
import 'package:maya_flutter/portal/admin/operations/inventory/presentation/screens/maintenance_screen.dart';
import 'package:maya_flutter/portal/admin/facility/presentation/screens/laboratories_screen.dart';
import 'package:maya_flutter/portal/transport/presentation/screens/driver_screen.dart';
import 'package:maya_flutter/portal/admin/operations/presentation/screens/employees_screen.dart';
import 'package:maya_flutter/portal/admin/payment/payroll/presentation/screens/payroll_dashboard_screen.dart';
import 'package:maya_flutter/core/presentation/app_shell.dart';
import 'package:maya_flutter/shared/features/elearning/presentation/screens/teacher_elearning_screen.dart';
import 'package:maya_flutter/shared/features/elearning/presentation/screens/student_elearning_screen.dart';
import 'package:maya_flutter/shared/features/elearning/presentation/screens/catalog_elearning_screen.dart';

CustomTransitionPage _buildPageTransition(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeOutQuart).animate(animation),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuart,
          )),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final tenant = ref.watch(tenantProvider);
  final featureService = ref.watch(featureServiceProvider);

  return GoRouter(
    initialLocation: '/',
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Coming Soon')),
      body: Center(
        child: Text('The route ${state.uri.path} is under construction.', style: const TextStyle(fontSize: 18)),
      ),
    ),
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isLoginRoute = state.uri.path == '/login';
      final isUnauthorizedRoute = state.uri.path == '/unauthorized';

      if (!isAuth && !isLoginRoute) {
        return '/login';
      }

      if (isAuth && authState.user != null) {
        if (isUnauthorizedRoute) {
          return null; // Always allow viewing the unauthorized screen if logged in
        }

        // Multi-tenant module access enforcement:
        final isModuleDisabledRoute = state.uri.path == '/module-disabled';
        if (!isModuleDisabledRoute &&
            !state.uri.path.startsWith('/tenants') &&
            !state.uri.path.startsWith('/settings') &&
            state.uri.path != '/') {
          if (!featureService.isRouteAllowed(tenant.features, state.uri.path)) {
            final modKey = featureService.getModuleKeyForRoute(state.uri.path) ?? 'feature';
            return '/module-disabled?module=$modKey';
          }
        }

        final role = authState.user!.role;
        final isRootRoute = state.uri.path == '/';

        // When logging in, or hitting the admin root route incorrectly
        if (isLoginRoute || isRootRoute) {
          if (role == 'student' && !state.uri.path.startsWith('/student')) {
            return '/student';
          }
          if (role == 'teacher' && !state.uri.path.startsWith('/teacher')) {
            return '/teacher';
          }
          if (role == 'parent' && !state.uri.path.startsWith('/parent')) {
            return '/parent';
          }
          if (role == 'admin' && isLoginRoute) {
            return '/';
          }
        }

        // Allow full access for all roles during testing/demo
        return null;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/unauthorized',
        builder: (context, state) => const UnauthorizedScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AdminDashboardScreen()),
          ),
          GoRoute(
            path: '/maya-ai',
            pageBuilder: (context, state) => _buildPageTransition(MayaAiScreen(
                initialSection: state.uri.queryParameters['section'])),
            routes: [
              GoRoute(
                path: ':section',
                pageBuilder: (context, state) => _buildPageTransition(
                    MayaAiScreen(
                        initialSection: state.pathParameters['section'])),
              ),
            ],
          ),
          GoRoute(
            path: '/bright-ai',
            pageBuilder: (context, state) => _buildPageTransition(MayaAiScreen(
                initialSection: state.uri.queryParameters['section'])),
            routes: [
              GoRoute(
                path: ':section',
                pageBuilder: (context, state) => _buildPageTransition(
                    MayaAiScreen(
                        initialSection: state.pathParameters['section'])),
              ),
            ],
          ),
          GoRoute(
            path: '/library',
            pageBuilder: (context, state) =>
                _buildPageTransition(const LibraryDashboardScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AddBookScreen()),
              ),
              GoRoute(
                path: 'book/:id',
                pageBuilder: (context, state) => _buildPageTransition(
                    BookDetailsScreen(bookId: state.pathParameters['id']!)),
              ),
              GoRoute(
                path: 'circulation',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CirculationScreen()),
              ),
              GoRoute(
                path: 'catalog',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CatalogScreen()),
              ),
              GoRoute(
                path: 'inventory',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const InventoryScreen()),
              ),
              GoRoute(
                path: 'acquisitions',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AcquisitionsScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/parent',
            pageBuilder: (context, state) =>
                _buildPageTransition(const ParentPlaceholderScreen(title: 'Parent Dashboard')),
            routes: [
              GoRoute(
                path: 'mayaai',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Maya AI')),
              ),
              GoRoute(
                path: 'teachers',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Teachers Directory')),
              ),
              GoRoute(
                path: 'drivers',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Drivers Directory')),
              ),
              GoRoute(
                path: 'children',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'My Children')),
              ),
              GoRoute(
                path: 'courses',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Online Courses')),
              ),
              GoRoute(
                path: 'certificates',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Certificates')),
              ),
              GoRoute(
                path: 'announcements',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Announcements')),
              ),
              GoRoute(
                path: 'messages',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Messages')),
              ),
              GoRoute(
                path: 'payments',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Payments & Fees')),
              ),
              GoRoute(
                path: 'settings',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const ParentPlaceholderScreen(title: 'Settings')),
              ),
            ],
          ),
          GoRoute(
            path: '/teacher',
            pageBuilder: (context, state) =>
                _buildPageTransition(const TeacherDashboardScreen()),
            routes: [
              GoRoute(
                path: 'classes',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const TeacherClassesScreen()),
              ),
              GoRoute(
                path: 'assignments',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const TeacherAssignmentsScreen()),
              ),
              GoRoute(
                path: 'attendance',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const TeacherAttendanceScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/student',
            pageBuilder: (context, state) =>
                _buildPageTransition(const StudentDashboardScreen()),
            routes: [
              GoRoute(
                path: 'courses',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentCoursesScreen()),
              ),
              GoRoute(
                path: 'assignments',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentAssignmentsScreen()),
              ),
              GoRoute(
                path: 'grades',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentGradesScreen()),
              ),
              GoRoute(
                path: 'manuals',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentPlaceholderScreen(title: 'Manuals')),
              ),
              GoRoute(
                path: 'mayaai',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentPlaceholderScreen(title: 'Maya AI')),
              ),
              GoRoute(
                path: 'profile',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const MyProfileScreen()),
              ),
              GoRoute(
                path: 'exams',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentExamsScreen()),
              ),
              GoRoute(
                path: 'elearning',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentCoursesScreen()),
              ),
              GoRoute(
                path: 'certificates',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentCertificatesScreen()),
              ),
              GoRoute(
                path: 'canteen',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentCanteenScreen()),
              ),
              GoRoute(
                path: 'hostel',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentHostelScreen()),
              ),
              GoRoute(
                path: 'library',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentLibraryScreen()),
              ),
              GoRoute(
                path: 'laboratory',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentLaboratoryScreen()),
              ),
              GoRoute(
                path: 'parents',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentParentsScreen()),
              ),
              GoRoute(
                path: 'teachers',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentTeachersScreen()),
              ),
              GoRoute(
                path: 'announcements',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentAnnouncementsScreen()),
              ),
              GoRoute(
                path: 'messages',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const MessagingScreen()),
              ),
              GoRoute(
                path: 'clubs',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentClubsScreen()),
              ),
              GoRoute(
                path: 'settings',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentSettingsScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/students',
            pageBuilder: (context, state) =>
                _buildPageTransition(const StudentsDirectoryScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AddStudentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    StudentProfileScreen(
                        studentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                _buildPageTransition(const SettingsScreen()),
          ),
          GoRoute(
            path: '/messages',
            pageBuilder: (context, state) =>
                _buildPageTransition(const MessagingScreen()),
            routes: [
              GoRoute(
                path: ':roomId',
                pageBuilder: (context, state) => _buildPageTransition(
                    ChatRoomScreen(roomId: state.pathParameters['roomId']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/parents',
            pageBuilder: (context, state) =>
                _buildPageTransition(const ParentsDirectoryScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AddParentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    ParentProfileScreen(parentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/support',
            pageBuilder: (context, state) =>
                _buildPageTransition(const SupportScreen()),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (context, state) =>
                _buildPageTransition(const ReportsScreen()),
          ),
          GoRoute(
            path: '/maya-ai',
            pageBuilder: (context, state) =>
                _buildPageTransition(const MayaAiScreen()),
          ),
          GoRoute(
            path: '/staff',
            pageBuilder: (context, state) =>
                _buildPageTransition(const StaffDirectoryScreen()),
            routes: [
              GoRoute(
                path: 'payroll',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const PayrollDashboardScreen()),
              ),
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AddStaffScreen()),
              ),
              GoRoute(
                path: 'departments',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const DepartmentsScreen()),
              ),
              GoRoute(
                path: 'leave',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const LeaveManagementScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    StaffProfileScreen(staffId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/classes',
            pageBuilder: (context, state) =>
                _buildPageTransition(const ClassesDirectoryScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AddClassScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    ClassProfileScreen(classId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/timetable',
            pageBuilder: (context, state) =>
                _buildPageTransition(const TimetableScreen()),
          ),
          GoRoute(
            path: '/inventory',
            pageBuilder: (context, state) =>
                _buildPageTransition(const school_inventory.InventoryScreen()),
            routes: [
              GoRoute(
                path: 'maintenance',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const MaintenanceScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/transport',
            pageBuilder: (context, state) =>
                _buildPageTransition(const TransportScreen()),
            routes: [
              GoRoute(
                path: 'driver',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const DriverScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/hostels',
            pageBuilder: (context, state) =>
                _buildPageTransition(const HostelDashboardScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    HostelDetailScreen(hostelId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/discipline',
            pageBuilder: (context, state) =>
                _buildPageTransition(const DisciplineDashboardScreen()),
          ),
          GoRoute(
            path: '/exams',
            pageBuilder: (context, state) =>
                _buildPageTransition(const ExamsDashboardScreen()),
          ),
          GoRoute(
            path: '/canteen',
            pageBuilder: (context, state) =>
                _buildPageTransition(const CanteenDashboardScreen()),
          ),
          GoRoute(
            path: '/visitors',
            pageBuilder: (context, state) =>
                _buildPageTransition(const VisitorDashboardScreen()),
            routes: [
              GoRoute(
                path: 'check-in',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const VisitorCheckInScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/alumni',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AlumniDirectoryScreen()),
          ),
          GoRoute(
            path: '/academics',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AcademicsScreen()),
            routes: [
              GoRoute(
                  path: 'add',
                  pageBuilder: (context, state) =>
                      _buildPageTransition(const AddAcademicItemScreen()),
                  routes: [
                    GoRoute(
                        path: 'year',
                        pageBuilder: (context, state) =>
                            _buildPageTransition(const AddYearWizard())),
                    GoRoute(
                        path: 'term',
                        pageBuilder: (context, state) =>
                            _buildPageTransition(const AddTermWizard())),
                    GoRoute(
                        path: 'curriculum',
                        pageBuilder: (context, state) =>
                            _buildPageTransition(const AddCurriculumWizard())),
                    GoRoute(
                        path: 'grade',
                        pageBuilder: (context, state) =>
                            _buildPageTransition(const AddGradeWizard())),
                    GoRoute(
                        path: 'subject',
                        pageBuilder: (context, state) =>
                            _buildPageTransition(const AddSubjectWizard())),
                    GoRoute(
                        path: 'assessment',
                        pageBuilder: (context, state) =>
                            _buildPageTransition(const AddAssessmentWizard())),
                    GoRoute(
                        path: 'grading_scale',
                        pageBuilder: (context, state) => _buildPageTransition(
                            const AddGradingScaleWizard())),
                  ]),
            ],
          ),
          GoRoute(
            path: '/attendance',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AttendanceScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    StudentAttendanceDetailScreen(
                        studentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/assignments',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AssignmentsScreen()),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CreateAssignmentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    AssignmentDetailScreen(
                        assignmentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/grades',
            pageBuilder: (context, state) =>
                _buildPageTransition(const GradesScreen()),
            routes: [
              GoRoute(
                path: 'entry',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const GradeEntryScreen()),
              ),
              GoRoute(
                path: 'assessment/create',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CreateAssessmentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    StudentGradeDetailScreen(
                        studentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/payments',
            pageBuilder: (context, state) =>
                _buildPageTransition(const PaymentsScreen()),
            routes: [
              GoRoute(
                path: 'invoice/create',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CreateInvoiceScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    PaymentDetailScreen(
                        transactionId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/finance/salaries',
            pageBuilder: (context, state) =>
                _buildPageTransition(const SalariesScreen()),
          ),
          GoRoute(
            path: '/communications',
            pageBuilder: (context, state) =>
                _buildPageTransition(const CommunicationsScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    MobileChatScreen(
                        conversationId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/notifications',
            pageBuilder: (context, state) =>
                _buildPageTransition(const NotificationsScreen()),
          ),
          GoRoute(
            path: '/announcements',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AnnouncementsScreen()),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CreateAnnouncementScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    AnnouncementDetailScreen(
                        announcementId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/calendar',
            pageBuilder: (context, state) =>
                _buildPageTransition(const CalendarScreen()),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (context, state) =>
                _buildPageTransition(const ReportsScreen()),
          ),
          GoRoute(
            path: '/documents',
            pageBuilder: (context, state) =>
                _buildPageTransition(const DocumentsScreen()),
          ),
          GoRoute(
            path: '/support',
            pageBuilder: (context, state) =>
                _buildPageTransition(const SupportScreen()),
          ),
          GoRoute(
            path: '/more',
            pageBuilder: (context, state) =>
                _buildPageTransition(const MobileMoreMenuScreen()),
          ),
          GoRoute(
            path: '/teachers',
            pageBuilder: (context, state) =>
                _buildPageTransition(const TeachersDirectoryScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const AddTeacherScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    TeacherProfileScreen(
                        teacherId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/elearning',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('E-Learning'))),
            routes: [
              GoRoute(
                path: 'teacher',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const TeacherElearningScreen()),
              ),
              GoRoute(
                path: 'student',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const StudentElearningScreen()),
              ),
              GoRoute(
                path: 'catalog',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const CatalogElearningScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/facility/laboratories',
            pageBuilder: (context, state) =>
                _buildPageTransition(const LaboratoriesScreen()),
          ),
          GoRoute(
            path: '/operations/employees',
            pageBuilder: (context, state) =>
                _buildPageTransition(const EmployeesScreen()),
          ),
          GoRoute(
            path: '/tenants',
            pageBuilder: (context, state) =>
                _buildPageTransition(const TenantManagementScreen()),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) =>
                    _buildPageTransition(const TenantWizardScreen()),
              ),
            ],
          ),
          GoRoute(
            path: '/module-disabled',
            pageBuilder: (context, state) => _buildPageTransition(
              ModuleDisabledScreen(
                moduleName: state.uri.queryParameters['module'] ?? 'Requested Feature',
              ),
            ),
          ),
        ],
      ),
    ],
  );
});
