import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_dashboard_model.dart';

final studentDashboardProvider = FutureProvider<StudentDashboardModel>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(milliseconds: 800));

  return StudentDashboardModel(
    currentGpa: 3.8,
    attendancePercentage: 96.5,
    pendingAssignments: 3,
    unreadMessages: 2,
    todayClasses: [
      TodayClass(
        subject: 'Advanced Mathematics',
        teacher: 'Dr. Sarah Jenkins',
        room: 'Room 302',
        time: '08:00 AM - 09:30 AM',
        status: 'Completed',
      ),
      TodayClass(
        subject: 'Physics II',
        teacher: 'Mr. Robert Chen',
        room: 'Lab 4',
        time: '09:45 AM - 11:15 AM',
        status: 'Ongoing',
      ),
      TodayClass(
        subject: 'World History',
        teacher: 'Mrs. Emily White',
        room: 'Room 105',
        time: '11:30 AM - 12:45 PM',
        status: 'Upcoming',
      ),
      TodayClass(
        subject: 'Computer Science',
        teacher: 'Mr. David Miller',
        room: 'Lab 1',
        time: '01:45 PM - 03:15 PM',
        status: 'Upcoming',
      ),
    ],
    announcements: [
      DashboardAnnouncement(
        title: 'Science Fair Registration Open',
        date: 'Today, 09:00 AM',
        type: 'Event',
        isNew: true,
      ),
      DashboardAnnouncement(
        title: 'Library Closed for Renovation',
        date: 'Yesterday',
        type: 'Alert',
        isNew: false,
      ),
      DashboardAnnouncement(
        title: 'Midterm Exam Schedule Released',
        date: 'Oct 12',
        type: 'Academic',
        isNew: false,
      ),
    ],
    upcomingTasks: [
      UpcomingTask(
        title: 'Calculus Assignment 4',
        subject: 'Mathematics',
        dueDate: 'Tomorrow, 11:59 PM',
        isUrgent: true,
      ),
      UpcomingTask(
        title: 'Physics Lab Report',
        subject: 'Physics II',
        dueDate: 'Oct 20, 08:00 AM',
        isUrgent: false,
      ),
      UpcomingTask(
        title: 'History Essay Draft',
        subject: 'World History',
        dueDate: 'Oct 22, 11:59 PM',
        isUrgent: false,
      ),
    ],
  );
});
