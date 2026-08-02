import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';
import 'package:maya_flutter/shared/features/auth/presentation/screens/login_screen.dart';
import 'package:maya_flutter/shared/features/auth/presentation/screens/unauthorized_screen.dart';
import 'package:maya_flutter/portal/pages/admin/home/presentation/screens/admin_dashboard.dart';
import 'package:maya_flutter/shared/features/messaging/presentation/screens/messaging_screen.dart';
import 'package:maya_flutter/shared/features/messaging/presentation/screens/chat_room_screen.dart';
import 'package:maya_flutter/portal/pages/student/presentation/screens/students_directory.dart';
import 'package:maya_flutter/portal/pages/student/presentation/screens/student_profile.dart';
import 'package:maya_flutter/portal/pages/student/presentation/screens/add_student_screen.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/settings_page.dart';
import 'package:maya_flutter/shared/menu/mobile_more_menu.dart';
import 'package:maya_flutter/portal/pages/teacher/presentation/screens/teachers_directory.dart';
import 'package:maya_flutter/portal/pages/teacher/presentation/screens/teacher_profile.dart';
import 'package:maya_flutter/portal/pages/teacher/presentation/screens/add_teacher_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/classes/presentation/screens/classes_directory_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/classes/presentation/screens/class_profile_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/classes/presentation/screens/add_class_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/academics_screen.dart';
import 'package:maya_flutter/portal/pages/parent/presentation/screens/parents_directory_screen.dart';
import 'package:maya_flutter/portal/pages/parent/presentation/screens/parent_profile.dart';
import 'package:maya_flutter/portal/pages/parent/presentation/screens/add_parent_screen.dart';
import 'package:maya_flutter/portal/pages/hr/staff/presentation/screens/staff_directory_screen.dart';
import 'package:maya_flutter/portal/pages/hr/staff/presentation/screens/staff_profile_screen.dart';
import 'package:maya_flutter/portal/pages/hr/staff/presentation/screens/add_staff_screen.dart';
import 'package:maya_flutter/portal/pages/hr/staff/presentation/screens/departments_screen.dart';
import 'package:maya_flutter/portal/pages/hr/staff/presentation/screens/leave_management_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/timetable/presentation/screens/timetable_screen.dart';
import 'package:maya_flutter/portal/pages/transport/presentation/screens/transport_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/add_academic_item_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_year_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_term_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_curriculum_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_grade_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_subject_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_assessment_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/academics/presentation/screens/wizards/add_grading_scale_wizard.dart';
import 'package:maya_flutter/portal/pages/teacher/attendance/presentation/screens/attendance_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/attendance/presentation/screens/student_attendance_detail_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/assignments/presentation/screens/assignments_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/assignments/presentation/screens/create_assignment_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/assignments/presentation/screens/assignment_detail_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/grades/presentation/screens/grades_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/grades/presentation/screens/grade_entry_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/grades/presentation/screens/create_assessment_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/grades/presentation/screens/student_grade_detail_screen.dart';
import 'package:maya_flutter/portal/pages/finance/payments/presentation/screens/payments_screen.dart';
import 'package:maya_flutter/portal/pages/finance/payments/presentation/screens/create_invoice_screen.dart';
import 'package:maya_flutter/portal/pages/finance/payments/presentation/screens/payment_detail_screen.dart';
import 'package:maya_flutter/shared/features/communication/presentation/screens/communications_screen.dart';
import 'package:maya_flutter/shared/features/communication/presentation/screens/mobile_chat_screen.dart';
import 'package:maya_flutter/shared/features/announcements/presentation/screens/announcements_screen.dart';
import 'package:maya_flutter/shared/features/announcements/presentation/screens/create_announcement_screen.dart';
import 'package:maya_flutter/shared/features/announcements/presentation/screens/announcement_detail_screen.dart';
import 'package:maya_flutter/shared/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:maya_flutter/portal/pages/admin/reports/presentation/screens/reports_screen.dart';
import 'package:maya_flutter/shared/features/documents/presentation/screens/documents_screen.dart';
import 'package:maya_flutter/shared/features/support/presentation/screens/support_screen.dart';
import 'package:maya_flutter/shared/features/maya_ai/presentation/screens/maya_ai_screen.dart';
import 'package:maya_flutter/shared/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/library_dashboard_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/circulation_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/catalog_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/inventory_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/acquisitions_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/add_book_screen.dart';
import 'package:maya_flutter/portal/pages/librarian/presentation/screens/book_details_screen.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/presentation/screens/hostel_dashboard_screen.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/presentation/screens/hostel_detail_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/discipline/presentation/screens/discipline_dashboard_screen.dart';
import 'package:maya_flutter/portal/pages/teacher/exams/presentation/screens/exams_dashboard_screen.dart';
import 'package:maya_flutter/portal/pages/operations/canteen/presentation/screens/canteen_dashboard_screen.dart';
import 'package:maya_flutter/portal/pages/operations/visitors/presentation/screens/visitor_dashboard_screen.dart';
import 'package:maya_flutter/portal/pages/operations/visitors/presentation/screens/visitor_check_in_screen.dart';
import 'package:maya_flutter/portal/pages/admin/people/alumni/presentation/screens/alumni_directory_screen.dart';
import 'package:maya_flutter/portal/pages/operations/inventory/presentation/screens/inventory_screen.dart'
    as school_inventory;
import 'package:maya_flutter/portal/pages/operations/inventory/presentation/screens/maintenance_screen.dart';
import 'package:maya_flutter/portal/pages/hr/payroll/presentation/screens/payroll_dashboard_screen.dart';
import 'package:maya_flutter/core/presentation/app_shell.dart';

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

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isLoginRoute = state.uri.path == '/login';
      final isUnauthorizedRoute = state.uri.path == '/unauthorized';

      if (!isAuth && !isLoginRoute) {
        return '/login';
      }
      if (isAuth && isLoginRoute) {
        return '/';
      }

      if (isAuth && authState.user != null) {
        final role = authState.user!.role.toLowerCase();
        final path = state.uri.path;

        if (isUnauthorizedRoute) {
          return null; // Always allow viewing the unauthorized screen if logged in
        }

        // Admin has full access
        if (role == 'admin') return null;

        // Teacher access
        if (role == 'teacher') {
          final allowedPrefixes = [
            '/',
            '/students',
            '/classes',
            '/attendance',
            '/grades',
            '/assignments',
            '/timetable',
            '/messages',
            '/calendar',
            '/announcements',
            '/library',
            '/documents',
            '/maya-ai'
          ];
          bool allowed = false;
          for (var prefix in allowedPrefixes) {
            if (path == prefix || path.startsWith('$prefix/')) {
              allowed = true;
              break;
            }
          }
          if (!allowed) return '/unauthorized';
          return null;
        }

        // Parent access
        if (role == 'parent') {
          final allowedPrefixes = [
            '/',
            '/students',
            '/payments',
            '/messages',
            '/calendar',
            '/announcements',
            '/documents',
            '/attendance',
            '/grades'
          ];
          bool allowed = false;
          for (var prefix in allowedPrefixes) {
            if (path == prefix || path.startsWith('$prefix/')) {
              allowed = true;
              break;
            }
          }
          if (!allowed) return '/unauthorized';
          return null;
        }

        // Student access
        if (role == 'student') {
          final allowedPrefixes = [
            '/',
            '/grades',
            '/assignments',
            '/timetable',
            '/calendar',
            '/announcements',
            '/library'
          ];
          bool allowed = false;
          for (var prefix in allowedPrefixes) {
            if (path == prefix || path.startsWith('$prefix/')) {
              allowed = true;
              break;
            }
          }
          if (!allowed) return '/unauthorized';
          return null;
        }

        // If role doesn't match known roles, deny access
        return '/unauthorized';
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
        ],
      ),
    ],
  );
});
