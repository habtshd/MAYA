class Assignment {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String assignedTo; // e.g., 'Grade 10 - A' or 'Group B'
  final DateTime createdDate;
  final DateTime dueDate;
  final String priority; // High, Medium, Low
  final String status; // Draft, Assigned, In Progress, Submitted, Overdue, Completed, Archived
  final int totalSubmissionsExpected;
  final int submissionsReceived;

  const Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.assignedTo,
    required this.createdDate,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.totalSubmissionsExpected,
    required this.submissionsReceived,
  });

  Assignment copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    String? assignedTo,
    DateTime? createdDate,
    DateTime? dueDate,
    String? priority,
    String? status,
    int? totalSubmissionsExpected,
    int? submissionsReceived,
  }) {
    return Assignment(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      assignedTo: assignedTo ?? this.assignedTo,
      createdDate: createdDate ?? this.createdDate,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      totalSubmissionsExpected: totalSubmissionsExpected ?? this.totalSubmissionsExpected,
      submissionsReceived: submissionsReceived ?? this.submissionsReceived,
    );
  }
}

class AssignmentSummary {
  final int total;
  final int active;
  final int pending;
  final int submitted;
  final int overdue;

  const AssignmentSummary({
    required this.total,
    required this.active,
    required this.pending,
    required this.submitted,
    required this.overdue,
  });
}

class AssignmentAnalytics {
  final double completionRate;
  final List<MonthlyTrend> submissionTrends;
  final double avgCompletionDays;
  
  const AssignmentAnalytics({
    required this.completionRate,
    required this.submissionTrends,
    required this.avgCompletionDays,
  });
}

class MonthlyTrend {
  final String month;
  final int completed;
  final int missed;

  const MonthlyTrend({required this.month, required this.completed, required this.missed});
}
