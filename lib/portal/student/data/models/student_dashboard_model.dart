class StudentDashboardModel {
  final double currentGpa;
  final double attendancePercentage;
  final int pendingAssignments;
  final int unreadMessages;
  final List<TodayClass> todayClasses;
  final List<DashboardAnnouncement> announcements;
  final List<UpcomingTask> upcomingTasks;

  StudentDashboardModel({
    required this.currentGpa,
    required this.attendancePercentage,
    required this.pendingAssignments,
    required this.unreadMessages,
    required this.todayClasses,
    required this.announcements,
    required this.upcomingTasks,
  });
}

class TodayClass {
  final String subject;
  final String teacher;
  final String room;
  final String time;
  final String status; // e.g., 'Upcoming', 'Ongoing', 'Completed'

  TodayClass({
    required this.subject,
    required this.teacher,
    required this.room,
    required this.time,
    required this.status,
  });
}

class DashboardAnnouncement {
  final String title;
  final String date;
  final String type; // e.g., 'Event', 'Academic', 'Alert'
  final bool isNew;

  DashboardAnnouncement({
    required this.title,
    required this.date,
    required this.type,
    required this.isNew,
  });
}

class UpcomingTask {
  final String title;
  final String subject;
  final String dueDate;
  final bool isUrgent;

  UpcomingTask({
    required this.title,
    required this.subject,
    required this.dueDate,
    this.isUrgent = false,
  });
}
