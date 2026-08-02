import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/widgets/premium_ai_button.dart';
import 'package:maya_flutter/core/theme/theme_provider.dart';
import 'package:maya_flutter/shared/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:maya_flutter/core/presentation/widgets/admin_profile_dialog.dart';

class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    try {
      final String location = GoRouterState.of(context).uri.toString();
      if (location == '/') return 0;
      if (location.startsWith('/students')) return 1;
      if (location.startsWith('/messages')) return 2;
      return 3; // Map all other routes to 'More'
    } catch (_) {
      return 0;
    }
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/students');
        break;
      case 2:
        context.go('/messages');
        break;
      case 3:
        context.go('/more');
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && theme.brightness == Brightness.dark);

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('Maya',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                IconButton(
                  onPressed: () =>
                      ref.read(themeProvider.notifier).toggleTheme(),
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 20,
                    color: isDark
                        ? const Color(0xFFE58D52)
                        : const Color(0xFF803B83),
                  ),
                  tooltip:
                      isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                ),
                const NotificationBell(),
                Padding(
                  padding: const EdgeInsets.only(right: 12.0, left: 4.0),
                  child: InkWell(
                    onTap: () => showAdminProfileDialog(context),
                    borderRadius: BorderRadius.circular(20),
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFF803B83),
                      child: Text(
                        'A',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: isDesktop
          ? null
          : BottomNavigationBar(
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_rounded),
                  activeIcon:
                      Icon(Icons.grid_view_rounded, color: Color(0xFFDB8750)),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_outline_rounded,
                      color: Color(0xFFDB8750)),
                  label: 'People',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_outlined),
                  activeIcon:
                      Icon(Icons.chat_outlined, color: Color(0xFFDB8750)),
                  label: 'Messages',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu_rounded),
                  activeIcon:
                      Icon(Icons.menu_rounded, color: Color(0xFFDB8750)),
                  label: 'More',
                ),
              ],
              currentIndex: _calculateSelectedIndex(context),
              selectedItemColor: const Color(0xFFDB8750),
              unselectedItemColor: Colors.grey,
              onTap: (index) => _onItemTapped(index, context),
              type: BottomNavigationBarType.fixed,
              backgroundColor: theme.cardColor,
            ),
      floatingActionButton: PremiumAiFloatingButton(
        onTap: () => _showMayaAiGlobalPopup(context),
      ),
      body: isDesktop
          ? Row(
              children: [
                const AppSidebar(),
                Expanded(child: child),
              ],
            )
          : child,
    );
  }

  void _showMayaAiGlobalPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final isDark = theme.brightness == Brightness.dark;
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580, maxHeight: 600),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Transform.translate(
                            offset: const Offset(0, 5.0),
                            child: Transform.scale(
                              scale: 2.8,
                              child: Image.asset(
                                'assets/images/mayaai_logo.png',
                                width: 28,
                                height: 28,
                                filterQuality: FilterQuality.high,
                                isAntiAlias: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('MayaAI System Assistant',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: theme.textTheme.bodyLarge?.color)),
                            Text('Global Diagnostic & Action Engine',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: theme.textTheme.bodySmall?.color
                                        ?.withValues(alpha: 0.7))),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E2430)
                          : const Color(0xFFF0F5FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.tips_and_updates_outlined,
                            color: Color(0xFF3B82F6), size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'MayaAI continuously monitors live data across all 7 school intelligence modules.',
                            style: TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Quick System Diagnostics',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildPopupDiagnosticTile(
                          ctx,
                          query: 'Grade 6 Mathematics Performance Shift',
                          finding:
                              'Average decreased by 12% compared to Term 1 assessments.',
                          action:
                              'Schedule curriculum review and assign after-school support tutors.',
                          severity: 'critical',
                        ),
                        _buildPopupDiagnosticTile(
                          ctx,
                          query: 'Staff Coverage & Absenteeism Alert',
                          finding:
                              '2 Primary school teachers currently on medical leave.',
                          action:
                              'Floater coverage active; zero classroom disruption detected.',
                          severity: 'info',
                        ),
                        _buildPopupDiagnosticTile(
                          ctx,
                          query: 'Overdue Tuition Accounts (\$12,450)',
                          finding:
                              '3 accounts over 30 days past due requiring automated notice.',
                          action:
                              'Send friendly automated Parent Portal notification and SMS reminder.',
                          severity: 'warning',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onSubmitted: (val) {
                      if (val.trim().isNotEmpty) {
                        Navigator.of(ctx).pop();
                        context.go('/maya-ai?section=chat');
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Ask MayaAI a question about school data...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFFE58D52)),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          context.go('/maya-ai?section=chat');
                        },
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Open Full MayaAI Command Center',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDB8750),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.go('/maya-ai');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPopupDiagnosticTile(BuildContext context,
      {required String query,
      required String finding,
      required String action,
      required String severity}) {
    final theme = Theme.of(context);
    final color = severity == 'critical'
        ? Colors.red
        : severity == 'warning'
            ? const Color(0xFFE58D52)
            : const Color(0xFF3B82F6);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                severity == 'critical'
                    ? Icons.error_outline
                    : severity == 'warning'
                        ? Icons.warning_amber_rounded
                        : Icons.lightbulb_outline,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(query,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: theme.textTheme.bodyLarge?.color)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(finding,
              style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color
                      ?.withValues(alpha: 0.85))),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text('💡 Action: $action',
                    style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/maya-ai?section=insights');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text('Execute', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 20, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.color
              ?.withValues(alpha: 0.5),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context,
      {IconData? icon,
      Widget? customIcon,
      required String title,
      required String route,
      bool isActive = false}) {
    final theme = Theme.of(context);
    const activeColor = Color(0xFFDB8750); // Requested color #DB8750
    final color = isActive
        ? activeColor
        : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.85);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: isActive
          ? BoxDecoration(
              color: activeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: activeColor.withValues(alpha: 0.3)),
            )
          : BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: customIcon ?? Icon(icon, color: color, size: 20),
          title: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
            ),
            child: Text(title),
          ),
          minLeadingWidth: 20,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          onTap: () {
            if (Scaffold.of(context).hasDrawer) {
              Navigator.pop(context); // Close drawer on mobile
            }
            context.go(route);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Try to get current route, fallback to '/' if not available
    String currentRoute = '/';
    try {
      currentRoute = GoRouterState.of(context).uri.toString();
    } catch (_) {}

    final theme = Theme.of(context);

    return Container(
      color: theme.cardColor,
      width: 260,
      child: Column(
        children: [
          // Header
          Padding(
            padding:
                const EdgeInsets.only(left: 20, top: 32, bottom: 20, right: 20),
            child: Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.school,
                            color: theme.primaryColor, size: 20);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Maya',
                          style: TextStyle(
                              color: theme.textTheme.bodyLarge?.color,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text('INTERNATIONAL SCHOOL OS',
                          style: TextStyle(
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.6),
                              fontSize: 9,
                              letterSpacing: 0.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSectionHeader(context, 'OVERVIEW'),
                _buildNavItem(context,
                    icon: Icons.dashboard_outlined,
                    title: 'Dashboard',
                    route: '/',
                    isActive: currentRoute == '/'),
                _buildNavItem(context,
                    customIcon: Transform.translate(offset: const Offset(0, 5.0), child: SizedBox(width: 20, height: 20, child: Transform.scale(scale: 2.8, child: Image.asset('assets/images/mayaai_logo.png', filterQuality: FilterQuality.high, isAntiAlias: true)))),
                    title: 'MayaAI',
                    route: '/maya-ai',
                    isActive: currentRoute == '/maya-ai'),
                _buildSectionHeader(context, 'PEOPLE'),
                _buildNavItem(context,
                    icon: Icons.person_outline_rounded,
                    title: 'Students',
                    route: '/students',
                    isActive: currentRoute.startsWith('/students')),
                _buildNavItem(context,
                    icon: Icons.cast_for_education_outlined,
                    title: 'Teachers',
                    route: '/teachers',
                    isActive: currentRoute.startsWith('/teachers')),
                _buildNavItem(context,
                    icon: Icons.badge_outlined,
                    title: 'Staff HR',
                    route: '/staff',
                    isActive: currentRoute == '/staff'),
                _buildNavItem(context,
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Payroll',
                    route: '/staff/payroll',
                    isActive: currentRoute.startsWith('/staff/payroll')),
                _buildNavItem(context,
                    icon: Icons.account_tree_outlined,
                    title: 'Departments',
                    route: '/staff/departments',
                    isActive: currentRoute.startsWith('/staff/departments')),
                _buildNavItem(context,
                    icon: Icons.event_busy_outlined,
                    title: 'Leave Mgmt',
                    route: '/staff/leave',
                    isActive: currentRoute.startsWith('/staff/leave')),
                _buildNavItem(context,
                    icon: Icons.family_restroom_outlined,
                    title: 'Parents',
                    route: '/parents',
                    isActive: currentRoute.startsWith('/parents')),
                _buildSectionHeader(context, 'ACADEMICS'),
                _buildNavItem(context,
                    icon: Icons.class_outlined,
                    title: 'Classes',
                    route: '/classes',
                    isActive: currentRoute.startsWith('/classes')),
                _buildNavItem(context,
                    icon: Icons.calendar_view_week_outlined,
                    title: 'Timetable',
                    route: '/timetable',
                    isActive: currentRoute.startsWith('/timetable')),
                _buildNavItem(context,
                    icon: Icons.auto_stories_outlined,
                    title: 'Academics',
                    route: '/academics',
                    isActive: currentRoute.startsWith('/academics')),
                _buildNavItem(context,
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Attendance',
                    route: '/attendance',
                    isActive: currentRoute.startsWith('/attendance')),
                _buildNavItem(context,
                    icon: Icons.assignment_outlined,
                    title: 'Assignments',
                    route: '/assignments',
                    isActive: currentRoute.startsWith('/assignments')),
                _buildNavItem(context,
                    icon: Icons.workspace_premium_outlined,
                    title: 'Grades',
                    route: '/grades',
                    isActive: currentRoute.startsWith('/grades')),
                _buildSectionHeader(context, 'OPERATIONS'),
                _buildNavItem(context,
                    icon: Icons.menu_book_outlined,
                    title: 'Library',
                    route: '/library',
                    isActive: currentRoute.startsWith('/library')),
                _buildNavItem(context,
                    icon: Icons.health_and_safety_outlined,
                    title: 'Student Support',
                    route: '/support',
                    isActive: currentRoute.startsWith('/support')),
                _buildNavItem(context,
                    icon: Icons.payments_outlined,
                    title: 'Payments',
                    route: '/payments',
                    isActive: currentRoute.startsWith('/payments')),
                _buildNavItem(context,
                    icon: Icons.analytics_outlined,
                    title: 'Reports & Analytics',
                    route: '/reports',
                    isActive: currentRoute.startsWith('/reports')),
                _buildNavItem(context,
                    icon: Icons.inventory_2_outlined,
                    title: 'Inventory',
                    route: '/inventory',
                    isActive: currentRoute == '/inventory'),
                _buildNavItem(context,
                    icon: Icons.build_outlined,
                    title: 'Maintenance',
                    route: '/inventory/maintenance',
                    isActive: currentRoute.startsWith('/inventory/maintenance')),
                _buildNavItem(context,
                    icon: Icons.directions_bus_outlined,
                    title: 'Transport',
                    route: '/transport',
                    isActive: currentRoute.startsWith('/transport')),
                _buildNavItem(context,
                    icon: Icons.chat_outlined,
                    title: 'Communications',
                    route: '/communications',
                    isActive: currentRoute.startsWith('/communications')),
                _buildNavItem(context,
                    icon: Icons.notifications_none_outlined,
                    title: 'Notifications',
                    route: '/notifications',
                    isActive: currentRoute.startsWith('/notifications')),
                _buildNavItem(context,
                    icon: Icons.notifications_active_outlined,
                    title: 'Announcements',
                    route: '/announcements',
                    isActive: currentRoute.startsWith('/announcements')),
                _buildNavItem(context,
                    icon: Icons.calendar_month_outlined,
                    title: 'Calendar',
                    route: '/calendar',
                    isActive: currentRoute.startsWith('/calendar')),
                _buildSectionHeader(context, 'INSIGHTS'),
                _buildNavItem(context,
                    icon: Icons.insights_outlined,
                    title: 'Reports',
                    route: '/reports',
                    isActive: currentRoute.startsWith('/reports')),
                _buildNavItem(context,
                    icon: Icons.folder_outlined,
                    title: 'Documents',
                    route: '/documents',
                    isActive: currentRoute.startsWith('/documents')),
                _buildNavItem(context,
                    icon: Icons.support_agent_outlined,
                    title: 'Student support',
                    route: '/support',
                    isActive: currentRoute.startsWith('/support')),
                _buildSectionHeader(context, 'SYSTEM'),
                _buildNavItem(context,
                    icon: Icons.tune_outlined,
                    title: 'Settings',
                    route: '/settings',
                    isActive: currentRoute.startsWith('/settings')),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
            ),
            child: Row(
              children: [
                Text('Academic year ',
                    style: TextStyle(
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.6),
                        fontSize: 11)),
                Text('2025 / 26',
                    style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
                Text(' • Term 2',
                    style: TextStyle(
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.6),
                        fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
