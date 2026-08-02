import 'package:flutter/material.dart';

class SidebarItem {
  final String title;
  final String route;
  final Widget? customIcon;

  const SidebarItem({
    required this.title,
    required this.route,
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
  'admin': const [
    SidebarSection(
      title: 'Home',
      icon: Icons.home_outlined,
      items: [
        SidebarItem(title: 'Dashboard', route: '/'),
        SidebarItem(title: 'MayaAI', route: '/maya-ai'), // Removed custom icon for const
        SidebarItem(title: 'Announcement', route: '/announcements'),
        SidebarItem(title: 'Notification', route: '/notifications'),
      ],
    ),
    SidebarSection(
      title: 'People',
      icon: Icons.people_outline,
      items: [
        SidebarItem(title: 'Staff HR', route: '/staff'),
        SidebarItem(title: 'Teachers', route: '/teachers'),
        SidebarItem(title: 'Students', route: '/students'),
        SidebarItem(title: 'Parents', route: '/parents'),
        SidebarItem(title: 'Alumnies', route: '/alumni'),
        SidebarItem(title: 'Visitors', route: '/visitors'),
      ],
    ),
    SidebarSection(
      title: 'Academics',
      icon: Icons.school_outlined,
      items: [
        SidebarItem(title: 'Classes', route: '/classes'),
        SidebarItem(title: 'Exams', route: '/exams'),
        SidebarItem(title: 'Grades', route: '/grades'),
        SidebarItem(title: 'Assignments', route: '/assignments'),
        SidebarItem(title: 'Attendance', route: '/attendance'),
        SidebarItem(title: 'Timetable', route: '/timetable'),
        SidebarItem(title: 'Calendar', route: '/calendar'),
      ],
    ),
    SidebarSection(
      title: 'Online Learning',
      icon: Icons.laptop_chromebook_outlined,
      items: [
        SidebarItem(title: 'Teacher', route: '/elearning/teacher'),
        SidebarItem(title: 'Student', route: '/elearning/student'),
        SidebarItem(title: 'Course Catalog', route: '/elearning/catalog'),
      ],
    ),
    SidebarSection(
      title: 'Finance',
      icon: Icons.account_balance_wallet_outlined,
      items: [
        SidebarItem(title: 'Payments', route: '/payments'),
        SidebarItem(title: 'Salaries', route: '/finance/salaries'),
        SidebarItem(title: 'Payroll', route: '/staff/payroll'),
      ],
    ),
    SidebarSection(
      title: 'Facility',
      icon: Icons.business_outlined,
      items: [
        SidebarItem(title: 'Hostel', route: '/hostel'),
        SidebarItem(title: 'Canteen', route: '/canteen'),
        SidebarItem(title: 'Library', route: '/library'),
        SidebarItem(title: 'Laboratories', route: '/facility/laboratories'),
      ],
    ),
    SidebarSection(
      title: 'Service',
      icon: Icons.support_agent_outlined,
      items: [
        SidebarItem(title: 'Discipline', route: '/discipline'),
        SidebarItem(title: 'Support', route: '/support'),
        SidebarItem(title: 'Communication', route: '/communications'),
      ],
    ),
    SidebarSection(
      title: 'Operations',
      icon: Icons.settings_applications_outlined,
      items: [
        SidebarItem(title: 'Inventories', route: '/inventory'),
        SidebarItem(title: 'Maintenances', route: '/inventory/maintenance'),
      ],
    ),
    SidebarSection(
      title: 'Transport',
      icon: Icons.directions_bus_outlined,
      items: [
        SidebarItem(title: 'Transport', route: '/transport'),
      ],
    ),
    SidebarSection(
      title: 'Files',
      icon: Icons.folder_outlined,
      items: [
        SidebarItem(title: 'Report', route: '/reports'),
        SidebarItem(title: 'Documents', route: '/documents'),
      ],
    ),
    SidebarSection(
      title: 'Settings',
      icon: Icons.tune_outlined,
      items: [
        SidebarItem(title: 'Settings', route: '/settings'),
      ],
    ),
  ],
  'teacher': const [
    SidebarSection(
      title: 'Home',
      icon: Icons.home_outlined,
      items: [
        SidebarItem(title: 'Dashboard', route: '/teacher'),
      ],
    ),
    SidebarSection(
      title: 'Academics',
      icon: Icons.school_outlined,
      items: [
        SidebarItem(title: 'My Classes', route: '/teacher/classes'),
        SidebarItem(title: 'Assignments', route: '/teacher/assignments'),
        SidebarItem(title: 'Attendance', route: '/teacher/attendance'),
      ],
    ),
  ],
  'student': const [
    SidebarSection(
      title: 'Home',
      icon: Icons.home_outlined,
      items: [
        SidebarItem(title: 'Dashboard', route: '/student'),
      ],
    ),
    SidebarSection(
      title: 'My Learning',
      icon: Icons.book_outlined,
      items: [
        SidebarItem(title: 'Courses', route: '/student/courses'),
        SidebarItem(title: 'Assignments', route: '/student/assignments'),
        SidebarItem(title: 'Grades', route: '/student/grades'),
      ],
    ),
  ],
  'parent': const [
    SidebarSection(
      title: 'Home',
      icon: Icons.home_outlined,
      items: [
        SidebarItem(title: 'Dashboard', route: '/parent'),
      ],
    ),
    SidebarSection(
      title: 'Children',
      icon: Icons.child_care_outlined,
      items: [
        SidebarItem(title: 'My Children', route: '/parent/children'),
        SidebarItem(title: 'Fees & Payments', route: '/parent/payments'),
      ],
    ),
  ],
  // Add other roles as needed (hr, librarian, etc.)
};
