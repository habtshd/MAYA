import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/unauthorized_screen.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard.dart';
import '../../features/messaging/presentation/screens/messaging_screen.dart';
import '../../features/messaging/presentation/screens/chat_room_screen.dart';
import '../../features/students/presentation/screens/students_directory.dart';
import '../../features/students/presentation/screens/student_profile.dart';
import '../../features/students/presentation/screens/add_student_screen.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/navigation/presentation/screens/mobile_more_menu.dart';
import '../../features/teachers/presentation/screens/teachers_directory.dart';
import '../../features/teachers/presentation/screens/teacher_profile.dart';
import '../../features/teachers/presentation/screens/add_teacher_screen.dart';
import '../../features/classes/presentation/screens/classes_directory_screen.dart';
import '../../features/classes/presentation/screens/class_profile_screen.dart';
import '../../features/classes/presentation/screens/add_class_screen.dart';
import '../../features/academics/presentation/screens/academics_screen.dart';
import '../../features/parents/presentation/screens/parents_directory_screen.dart';
import '../../features/parents/presentation/screens/parent_profile.dart';
import '../../features/parents/presentation/screens/add_parent_screen.dart';
import '../../features/staff/presentation/screens/staff_directory_screen.dart';
import '../../features/staff/presentation/screens/staff_profile_screen.dart';
import '../../features/staff/presentation/screens/add_staff_screen.dart';
import '../../features/timetable/presentation/screens/timetable_screen.dart';
import '../../features/transport/presentation/screens/transport_screen.dart';
import '../../features/academics/presentation/screens/add_academic_item_screen.dart';
import '../../features/academics/presentation/screens/wizards/add_year_wizard.dart';
import '../../features/academics/presentation/screens/wizards/add_term_wizard.dart';
import '../../features/academics/presentation/screens/wizards/add_curriculum_wizard.dart';
import '../../features/academics/presentation/screens/wizards/add_grade_wizard.dart';
import '../../features/academics/presentation/screens/wizards/add_subject_wizard.dart';
import '../../features/academics/presentation/screens/wizards/add_assessment_wizard.dart';
import '../../features/academics/presentation/screens/wizards/add_grading_scale_wizard.dart';
import '../../features/attendance/presentation/screens/attendance_screen.dart';
import '../../features/attendance/presentation/screens/student_attendance_detail_screen.dart';
import '../../features/assignments/presentation/screens/assignments_screen.dart';
import '../../features/assignments/presentation/screens/create_assignment_screen.dart';
import '../../features/assignments/presentation/screens/assignment_detail_screen.dart';
import '../../features/grades/presentation/screens/grades_screen.dart';
import '../../features/grades/presentation/screens/grade_entry_screen.dart';
import '../../features/grades/presentation/screens/create_assessment_screen.dart';
import '../../features/grades/presentation/screens/student_grade_detail_screen.dart';
import '../../features/payments/presentation/screens/payments_screen.dart';
import '../../features/payments/presentation/screens/create_invoice_screen.dart';
import '../../features/payments/presentation/screens/payment_detail_screen.dart';
import '../../features/communication/presentation/screens/communications_screen.dart';
import '../../features/communication/presentation/screens/mobile_chat_screen.dart';
import '../../features/announcements/presentation/screens/announcements_screen.dart';
import '../../features/announcements/presentation/screens/create_announcement_screen.dart';
import '../../features/announcements/presentation/screens/announcement_detail_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/support/presentation/screens/support_screen.dart';
import '../../features/maya_ai/presentation/screens/maya_ai_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../presentation/app_shell.dart';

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
        if (authState.user!.role != 'admin' && !isUnauthorizedRoute) {
          return '/unauthorized';
        }
        if (authState.user!.role == 'admin' && isUnauthorizedRoute) {
          return '/';
        }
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
            pageBuilder: (context, state) => _buildPageTransition(
                MayaAiScreen(initialSection: state.uri.queryParameters['section'])),
            routes: [
              GoRoute(
                path: ':section',
                pageBuilder: (context, state) => _buildPageTransition(
                    MayaAiScreen(initialSection: state.pathParameters['section'])),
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
                pageBuilder: (context, state) => _buildPageTransition(const AddStudentScreen()),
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
                pageBuilder: (context, state) => _buildPageTransition(const AddParentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    ParentProfileScreen(parentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/staff',
            pageBuilder: (context, state) =>
                _buildPageTransition(const StaffDirectoryScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => _buildPageTransition(const AddStaffScreen()),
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
                pageBuilder: (context, state) => _buildPageTransition(const AddClassScreen()),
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
            path: '/transport',
            pageBuilder: (context, state) =>
                _buildPageTransition(const TransportScreen()),
          ),
          GoRoute(
            path: '/academics',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AcademicsScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => _buildPageTransition(const AddAcademicItemScreen()),
                routes: [
                  GoRoute(path: 'year', pageBuilder: (context, state) => _buildPageTransition(const AddYearWizard())),
                  GoRoute(path: 'term', pageBuilder: (context, state) => _buildPageTransition(const AddTermWizard())),
                  GoRoute(path: 'curriculum', pageBuilder: (context, state) => _buildPageTransition(const AddCurriculumWizard())),
                  GoRoute(path: 'grade', pageBuilder: (context, state) => _buildPageTransition(const AddGradeWizard())),
                  GoRoute(path: 'subject', pageBuilder: (context, state) => _buildPageTransition(const AddSubjectWizard())),
                  GoRoute(path: 'assessment', pageBuilder: (context, state) => _buildPageTransition(const AddAssessmentWizard())),
                  GoRoute(path: 'grading_scale', pageBuilder: (context, state) => _buildPageTransition(const AddGradingScaleWizard())),
                ]
              ),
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
                    StudentAttendanceDetailScreen(studentId: state.pathParameters['id']!)),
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
                pageBuilder: (context, state) => _buildPageTransition(const CreateAssignmentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    AssignmentDetailScreen(assignmentId: state.pathParameters['id']!)),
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
                pageBuilder: (context, state) => _buildPageTransition(const GradeEntryScreen()),
              ),
              GoRoute(
                path: 'assessment/create',
                pageBuilder: (context, state) => _buildPageTransition(const CreateAssessmentScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    StudentGradeDetailScreen(studentId: state.pathParameters['id']!)),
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
                pageBuilder: (context, state) => _buildPageTransition(const CreateInvoiceScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    PaymentDetailScreen(transactionId: state.pathParameters['id']!)),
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
                    MobileChatScreen(conversationId: state.pathParameters['id']!)),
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
                pageBuilder: (context, state) => _buildPageTransition(const CreateAnnouncementScreen()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    AnnouncementDetailScreen(announcementId: state.pathParameters['id']!)),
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
