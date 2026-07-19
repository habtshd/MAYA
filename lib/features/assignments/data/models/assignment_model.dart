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

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      assignedTo: json['assignedTo'] as String? ?? '',
      createdDate: DateTime.tryParse(json['createdDate'] ?? '') ?? DateTime.now(),
      dueDate: DateTime.tryParse(json['dueDate'] ?? '') ?? DateTime.now(),
      priority: json['priority'] as String? ?? 'Medium',
      status: json['status'] as String? ?? 'Draft',
      totalSubmissionsExpected: json['totalSubmissionsExpected'] as int? ?? 0,
      submissionsReceived: json['submissionsReceived'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'assignedTo': assignedTo,
      'createdDate': createdDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'priority': priority,
      'status': status,
      'totalSubmissionsExpected': totalSubmissionsExpected,
      'submissionsReceived': submissionsReceived,
    };
  }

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

  factory AssignmentSummary.fromJson(Map<String, dynamic> json) {
    return AssignmentSummary(
      total: json['total'] as int? ?? 0,
      active: json['active'] as int? ?? 0,
      pending: json['pending'] as int? ?? 0,
      submitted: json['submitted'] as int? ?? 0,
      overdue: json['overdue'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'active': active,
      'pending': pending,
      'submitted': submitted,
      'overdue': overdue,
    };
  }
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

  factory AssignmentAnalytics.fromJson(Map<String, dynamic> json) {
    return AssignmentAnalytics(
      completionRate: (json['completionRate'] as num?)?.toDouble() ?? 0.0,
      submissionTrends: (json['submissionTrends'] as List?)?.map((x) => MonthlyTrend.fromJson(x)).toList() ?? [],
      avgCompletionDays: (json['avgCompletionDays'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completionRate': completionRate,
      'submissionTrends': submissionTrends.map((x) => x.toJson()).toList(),
      'avgCompletionDays': avgCompletionDays,
    };
  }
}

class MonthlyTrend {
  final String month;
  final int completed;
  final int missed;

  const MonthlyTrend({required this.month, required this.completed, required this.missed});

  factory MonthlyTrend.fromJson(Map<String, dynamic> json) {
    return MonthlyTrend(
      month: json['month'] as String? ?? '',
      completed: json['completed'] as int? ?? 0,
      missed: json['missed'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'completed': completed,
      'missed': missed,
    };
  }
}
