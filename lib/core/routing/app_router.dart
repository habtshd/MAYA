import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard.dart';
import '../../features/messaging/presentation/screens/messaging_screen.dart';
import '../../features/messaging/presentation/screens/chat_room_screen.dart';
import '../../features/students/presentation/screens/students_directory.dart';
import '../../features/students/presentation/screens/student_profile.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/announcements/presentation/announcements_page.dart';
import '../../features/navigation/presentation/screens/mobile_more_menu.dart';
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

      if (!isAuth && !isLoginRoute) {
        return '/login';
      }
      if (isAuth && isLoginRoute) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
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
            pageBuilder: (context, state) =>
                _buildPageTransition(const AdminDashboardScreen(initialTab: 3)),
          ),
          GoRoute(
            path: '/students',
            pageBuilder: (context, state) =>
                _buildPageTransition(const StudentsDirectoryScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _buildPageTransition(
                    StudentProfileScreen(
                        studentId: state.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/announcements',
            pageBuilder: (context, state) =>
                _buildPageTransition(const AnnouncementsScreen()),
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
            path: '/more',
            pageBuilder: (context, state) =>
                _buildPageTransition(const MobileMoreMenuScreen()),
          ),
        ],
      ),
    ],
  );
});
