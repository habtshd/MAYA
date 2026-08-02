import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminSidebar extends StatefulWidget {
  const AdminSidebar({super.key});

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar> {
  // Store expanded state for each section to keep them open when clicking inside
  final Map<String, bool> _expandedSections = {
    'Home': true,
  };

  Widget _buildNavItem(
    BuildContext context, {
    IconData? icon,
    Widget? customIcon,
    required String title,
    required String route,
    required bool isActive,
  }) {
    final theme = Theme.of(context);
    const activeColor = Color(0xFFDB8750);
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
          leading: customIcon ?? Icon(icon, color: color, size: 18),
          title: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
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

  Widget _buildExpandableSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
    required String currentRoute,
  }) {
    final theme = Theme.of(context);
    
    // Check if any child is active to auto-expand
    // This is a naive check; ideally we'd pass a list of routes and check if currentRoute starts with any.
    // For now, we rely on the _expandedSections map.
    bool isExpanded = _expandedSections[title] ?? false;

    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _expandedSections[title] = expanded;
          });
        },
        leading: Icon(icon, size: 20, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7)),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.9),
          ),
        ),
        tilePadding: const EdgeInsets.symmetric(horizontal: 20),
        childrenPadding: const EdgeInsets.only(left: 12, bottom: 8),
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.only(left: 20, top: 32, bottom: 20, right: 20),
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
                        return Icon(Icons.school, color: theme.primaryColor, size: 20);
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
                      Text('ADMIN PORTAL',
                          style: TextStyle(
                              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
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
                _buildExpandableSection(context, title: 'Home', icon: Icons.home_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Dashboard', route: '/', isActive: currentRoute == '/'),
                  _buildNavItem(context, title: 'MayaAI', route: '/maya-ai', isActive: currentRoute == '/maya-ai',
                    customIcon: Transform.translate(offset: const Offset(0, 5.0), child: SizedBox(width: 18, height: 18, child: Transform.scale(scale: 2.8, child: Image.asset('assets/images/mayaai_logo.png', filterQuality: FilterQuality.high, isAntiAlias: true))))),
                  _buildNavItem(context, title: 'Announcement', route: '/announcements', isActive: currentRoute.startsWith('/announcements')),
                  _buildNavItem(context, title: 'Notification', route: '/notifications', isActive: currentRoute.startsWith('/notifications')),
                ]),
                
                _buildExpandableSection(context, title: 'People', icon: Icons.people_outline, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Staff HR', route: '/staff', isActive: currentRoute == '/staff'),
                  _buildNavItem(context, title: 'Teachers', route: '/teachers', isActive: currentRoute.startsWith('/teachers')),
                  _buildNavItem(context, title: 'Students', route: '/students', isActive: currentRoute.startsWith('/students')),
                  _buildNavItem(context, title: 'Parents', route: '/parents', isActive: currentRoute.startsWith('/parents')),
                  _buildNavItem(context, title: 'Alumnies', route: '/alumni', isActive: currentRoute.startsWith('/alumni')),
                  _buildNavItem(context, title: 'Visitors', route: '/visitors', isActive: currentRoute.startsWith('/visitors')),
                ]),

                _buildExpandableSection(context, title: 'Academics', icon: Icons.school_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Classes', route: '/classes', isActive: currentRoute.startsWith('/classes')),
                  _buildNavItem(context, title: 'Exams', route: '/exams', isActive: currentRoute.startsWith('/exams')),
                  _buildNavItem(context, title: 'Grades', route: '/grades', isActive: currentRoute.startsWith('/grades')),
                  _buildNavItem(context, title: 'Assignments', route: '/assignments', isActive: currentRoute.startsWith('/assignments')),
                  _buildNavItem(context, title: 'Attendance', route: '/attendance', isActive: currentRoute.startsWith('/attendance')),
                  _buildNavItem(context, title: 'Timetable', route: '/timetable', isActive: currentRoute.startsWith('/timetable')),
                  _buildNavItem(context, title: 'Calendar', route: '/calendar', isActive: currentRoute.startsWith('/calendar')),
                ]),

                _buildExpandableSection(context, title: 'Online Learning', icon: Icons.laptop_chromebook_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Teacher', route: '/elearning/teacher', isActive: currentRoute.startsWith('/elearning/teacher')),
                  _buildNavItem(context, title: 'Student', route: '/elearning/student', isActive: currentRoute.startsWith('/elearning/student')),
                  _buildNavItem(context, title: 'Course Catalog', route: '/elearning/catalog', isActive: currentRoute.startsWith('/elearning/catalog')),
                ]),

                _buildExpandableSection(context, title: 'Finance', icon: Icons.account_balance_wallet_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Payments', route: '/payments', isActive: currentRoute.startsWith('/payments')),
                  _buildNavItem(context, title: 'Salaries', route: '/finance/salaries', isActive: currentRoute.startsWith('/finance/salaries')),
                  _buildNavItem(context, title: 'Payroll', route: '/staff/payroll', isActive: currentRoute.startsWith('/staff/payroll')),
                ]),

                _buildExpandableSection(context, title: 'Facility', icon: Icons.business_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Hostel', route: '/hostel', isActive: currentRoute.startsWith('/hostel')),
                  _buildNavItem(context, title: 'Canteen', route: '/canteen', isActive: currentRoute.startsWith('/canteen')),
                  _buildNavItem(context, title: 'Library', route: '/library', isActive: currentRoute.startsWith('/library')),
                  _buildNavItem(context, title: 'Laboratories', route: '/facility/laboratories', isActive: currentRoute.startsWith('/facility/laboratories')),
                ]),

                _buildExpandableSection(context, title: 'Service', icon: Icons.support_agent_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Discipline', route: '/discipline', isActive: currentRoute.startsWith('/discipline')),
                  _buildNavItem(context, title: 'Support', route: '/support', isActive: currentRoute.startsWith('/support')),
                  _buildNavItem(context, title: 'Communication', route: '/communications', isActive: currentRoute.startsWith('/communications')),
                ]),

                _buildExpandableSection(context, title: 'Operations', icon: Icons.settings_applications_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Inventories', route: '/inventory', isActive: currentRoute == '/inventory'),
                  _buildNavItem(context, title: 'Maintenances', route: '/inventory/maintenance', isActive: currentRoute.startsWith('/inventory/maintenance')),
                ]),

                _buildExpandableSection(context, title: 'Transport', icon: Icons.directions_bus_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Transport', route: '/transport', isActive: currentRoute.startsWith('/transport')),
                ]),

                _buildExpandableSection(context, title: 'Files', icon: Icons.folder_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Report', route: '/reports', isActive: currentRoute.startsWith('/reports')),
                  _buildNavItem(context, title: 'Documents', route: '/documents', isActive: currentRoute.startsWith('/documents')),
                ]),

                _buildExpandableSection(context, title: 'Settings', icon: Icons.tune_outlined, currentRoute: currentRoute, children: [
                  _buildNavItem(context, title: 'Settings', route: '/settings', isActive: currentRoute.startsWith('/settings')),
                ]),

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
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                        fontSize: 11)),
                Text('2025 / 26',
                    style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
                Text(' • Term 2',
                    style: TextStyle(
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                        fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
