import 'package:flutter/material.dart';

class SidebarItem {
  final String title;
  final String route;
  final IconData? icon;
  final Widget? customIcon;

  const SidebarItem({
    required this.title,
    required this.route,
    this.icon,
    this.customIcon,
  });
}

class SidebarSection {
  final String title;
  final IconData icon;
  final List<SidebarItem> items;

  const SidebarSection({
    required this.title,
    required this.icon,
    required this.items,
  });
}

// Global configuration map for sidebars based on user roles
final Map<String, List<SidebarSection>> portalMenus = {
  'admin': [
    SidebarSection(title: 'Home', icon: Icons.home_outlined, items: [
        const SidebarItem(title: 'Dashboard', route: '/', icon: Icons.dashboard_outlined),
        SidebarItem(
          title: 'MayaAI', 
          route: '/maya-ai', 
          customIcon: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Transform.translate(
                offset: const Offset(0, 3.0),
                child: Transform.scale(
                  scale: 2.8,
                  child: Image.asset(
                    'assets/images/mayaai_logo.png',
                    width: 18,
                    height: 18,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SidebarItem(title: 'Announcement', route: '/announcements', icon: Icons.campaign_outlined),
        const SidebarItem(title: 'Notification', route: '/notifications', icon: Icons.notifications_none),
      ],
    ),
    const SidebarSection(
      title: 'People',
      icon: Icons.people_outline,
      items: [
        SidebarItem(title: 'Staff HR', route: '/staff', icon: Icons.badge_outlined),
        SidebarItem(title: 'Teachers', route: '/teachers', icon: Icons.person_4_outlined),
        SidebarItem(title: 'Students', route: '/students', icon: Icons.face),
        SidebarItem(title: 'Parents', route: '/parents', icon: Icons.family_restroom),
        SidebarItem(title: 'Alumnies', route: '/alumni', icon: Icons.school_outlined),
        SidebarItem(title: 'Visitors', route: '/visitors', icon: Icons.directions_walk),
      ],
    ),
    const SidebarSection(
      title: 'Academics',
      icon: Icons.school_outlined,
      items: [
        SidebarItem(title: 'Classes', route: '/classes', icon: Icons.meeting_room_outlined),
        SidebarItem(title: 'Exams', route: '/exams', icon: Icons.assignment_outlined),
        SidebarItem(title: 'Grades', route: '/grades', icon: Icons.military_tech_outlined),
        SidebarItem(title: 'Assignments', route: '/assignments', icon: Icons.assignment_turned_in_outlined),
        SidebarItem(title: 'Attendance', route: '/attendance', icon: Icons.fact_check_outlined),
        SidebarItem(title: 'Timetable', route: '/timetable', icon: Icons.view_timeline_outlined),
        SidebarItem(title: 'Calendar', route: '/calendar', icon: Icons.calendar_month_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Online Learning',
      icon: Icons.laptop_chromebook_outlined,
      items: [
        SidebarItem(title: 'Teacher', route: '/elearning/teacher', icon: Icons.laptop_chromebook_outlined),
        SidebarItem(title: 'Student', route: '/elearning/student', icon: Icons.computer_outlined),
        SidebarItem(title: 'Course Catalog', route: '/elearning/catalog', icon: Icons.menu_book_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Finance',
      icon: Icons.account_balance_wallet_outlined,
      items: [
        SidebarItem(title: 'Payments', route: '/payments', icon: Icons.payments_outlined),
        SidebarItem(title: 'Salaries', route: '/finance/salaries', icon: Icons.account_balance_wallet_outlined),
        SidebarItem(title: 'Payroll', route: '/staff/payroll', icon: Icons.request_quote_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Facility',
      icon: Icons.business_outlined,
      items: [
        SidebarItem(title: 'Hostel', route: '/hostels', icon: Icons.hotel_outlined),
        SidebarItem(title: 'Canteen', route: '/canteen', icon: Icons.restaurant_outlined),
        SidebarItem(title: 'Library', route: '/library', icon: Icons.local_library_outlined),
        SidebarItem(title: 'Laboratories', route: '/facility/laboratories', icon: Icons.science_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Service',
      icon: Icons.support_agent_outlined,
      items: [
        SidebarItem(title: 'Discipline', route: '/discipline', icon: Icons.gavel_outlined),
        SidebarItem(title: 'Support', route: '/support', icon: Icons.support_agent_outlined),
        SidebarItem(title: 'Communication', route: '/communications', icon: Icons.chat_bubble_outline),
      ],
    ),
    const SidebarSection(
      title: 'Operations',
      icon: Icons.settings_applications_outlined,
      items: [
        SidebarItem(title: 'Inventories', route: '/inventory', icon: Icons.inventory_2_outlined),
        SidebarItem(title: 'Employes', route: '/operations/employees', icon: Icons.badge_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Transport',
      icon: Icons.directions_bus_outlined,
      items: [
        SidebarItem(title: 'Transport', route: '/transport', icon: Icons.directions_bus_outlined),
        SidebarItem(title: 'Driver', route: '/transport/driver', icon: Icons.person_outline),
      ],
    ),
    const SidebarSection(
      title: 'Files',
      icon: Icons.folder_outlined,
      items: [
        SidebarItem(title: 'Report', route: '/reports', icon: Icons.bar_chart_outlined),
        SidebarItem(title: 'Documents', route: '/documents', icon: Icons.folder_open_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Settings',
      icon: Icons.tune_outlined,
      items: [
        SidebarItem(title: 'Settings', route: '/settings', icon: Icons.settings_outlined),
      ],
    ),
  ],
  'teacher': const [
    SidebarSection(title: 'Home', icon: Icons.home_outlined, items: [
        SidebarItem(title: 'Dashboard', route: '/teacher', icon: Icons.dashboard_outlined),
      ],
    ),
    SidebarSection(
      title: 'Academics',
      icon: Icons.school_outlined,
      items: [
        SidebarItem(title: 'My Classes', route: '/teacher/classes', icon: Icons.meeting_room_outlined),
        SidebarItem(title: 'Assignments', route: '/teacher/assignments', icon: Icons.assignment_outlined),
        SidebarItem(title: 'Attendance', route: '/teacher/attendance', icon: Icons.fact_check_outlined),
      ],
    ),
  ],
  'student': [
    SidebarSection(
      title: 'Home',
      icon: Icons.home_outlined,
      items: [
        const SidebarItem(title: 'Dashboard', route: '/student', icon: Icons.dashboard_outlined),
        SidebarItem(
          title: 'Maya AI', 
          route: '/student/mayaai', 
          customIcon: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Transform.translate(
                offset: const Offset(0, 3.0),
                child: Transform.scale(
                  scale: 2.8,
                  child: Image.asset(
                    'assets/images/mayaai_logo.png',
                    width: 18,
                    height: 18,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    const SidebarSection(
      title: 'Academics',
      icon: Icons.school_outlined,
      items: [
        SidebarItem(title: 'My Profile', route: '/student/profile', icon: Icons.person_outline),
        SidebarItem(title: 'Grade Report', route: '/student/grades', icon: Icons.receipt_long_outlined),
        SidebarItem(title: 'Exams', route: '/student/exams', icon: Icons.quiz_outlined),
        SidebarItem(title: 'Assessments', route: '/student/assignments', icon: Icons.assignment_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Online Learning',
      icon: Icons.laptop_chromebook_outlined,
      items: [
        SidebarItem(title: 'Courses', route: '/student/elearning', icon: Icons.play_lesson_outlined),
        SidebarItem(title: 'Certificates', route: '/student/certificates', icon: Icons.workspace_premium_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Services',
      icon: Icons.room_service_outlined,
      items: [
        SidebarItem(title: 'Canteen', route: '/student/canteen', icon: Icons.restaurant_outlined),
        SidebarItem(title: 'Hostel', route: '/student/hostel', icon: Icons.bed_outlined),
        SidebarItem(title: 'Library', route: '/student/library', icon: Icons.local_library_outlined),
        SidebarItem(title: 'Laboratory', route: '/student/laboratory', icon: Icons.science_outlined),
      ],
    ),
    const SidebarSection(
      title: 'People',
      icon: Icons.people_outline,
      items: [
        SidebarItem(title: 'My Parent', route: '/student/parents', icon: Icons.family_restroom_outlined),
        SidebarItem(title: 'My Teacher', route: '/student/teachers', icon: Icons.badge_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Operations',
      icon: Icons.campaign_outlined,
      items: [
        SidebarItem(title: 'Announcements', route: '/student/announcements', icon: Icons.campaign_outlined),
        SidebarItem(title: 'Message', route: '/student/messages', icon: Icons.message_outlined),
        SidebarItem(title: 'Clubs', route: '/student/clubs', icon: Icons.groups_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Settings',
      icon: Icons.settings_outlined,
      items: [
        SidebarItem(title: 'Settings', route: '/student/settings', icon: Icons.settings_outlined),
      ],
    ),
  ],
  'parent': [
    SidebarSection(title: 'Home', icon: Icons.home_outlined, items: [
        const SidebarItem(title: 'Dashboard', route: '/parent', icon: Icons.dashboard_outlined),
        SidebarItem(
          title: 'Maya AI', 
          route: '/parent/mayaai', 
          customIcon: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Transform.translate(
                offset: const Offset(0, 3.0),
                child: Transform.scale(
                  scale: 2.8,
                  child: Image.asset(
                    'assets/images/mayaai_logo.png',
                    width: 18,
                    height: 18,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    const SidebarSection(
      title: 'People',
      icon: Icons.people_outline,
      items: [
        SidebarItem(title: 'Teachers', route: '/parent/teachers', icon: Icons.badge_outlined),
        SidebarItem(title: 'Drivers', route: '/parent/drivers', icon: Icons.directions_bus_outlined),
        SidebarItem(title: 'My Child', route: '/parent/children', icon: Icons.child_care_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Online Learning',
      icon: Icons.laptop_chromebook_outlined,
      items: [
        SidebarItem(title: 'Course', route: '/parent/courses', icon: Icons.play_lesson_outlined),
        SidebarItem(title: 'Certificate', route: '/parent/certificates', icon: Icons.workspace_premium_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Operations',
      icon: Icons.campaign_outlined,
      items: [
        SidebarItem(title: 'Announcements', route: '/parent/announcements', icon: Icons.campaign_outlined),
        SidebarItem(title: 'Message', route: '/parent/messages', icon: Icons.message_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Payments',
      icon: Icons.payments_outlined,
      items: [
        SidebarItem(title: 'Payment', route: '/parent/payments', icon: Icons.payments_outlined),
      ],
    ),
    const SidebarSection(
      title: 'Settings',
      icon: Icons.settings_outlined,
      items: [
        SidebarItem(title: 'Settings', route: '/parent/settings', icon: Icons.settings_outlined),
      ],
    ),
  ],
  // Add other roles as needed (hr, librarian, etc.)
};
