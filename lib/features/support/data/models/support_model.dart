class SupportNote {
  final String id;
  final String content;
  final String author;
  final DateTime createdAt;

  const SupportNote({
    required this.id,
    required this.content,
    required this.author,
    required this.createdAt,
  });

  factory SupportNote.fromJson(Map<String, dynamic> json) {
    return SupportNote(
      id: json['id'] as String,
      content: json['content'] as String,
      author: json['author'] as String? ?? 'Staff',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class SupportCase {
  final String id;
  final String studentName;
  final String studentId;
  final String grade;
  final String supportType; // 'Behavioral', 'Academic', 'Emotional', 'Medical', 'Social', 'Language'
  final String priority; // 'Low', 'Medium', 'High', 'Urgent'
  final String status; // 'New', 'In Progress', 'Monitoring', 'Resolved', 'Closed'
  final String assignedTo;
  final String description;
  final DateTime? nextFollowUp;
  final DateTime createdAt;
  final List<SupportNote> history;
  final String? referralSource;
  final bool hasInterventionPlan;

  const SupportCase({
    required this.id,
    required this.studentName,
    required this.studentId,
    required this.grade,
    required this.supportType,
    required this.priority,
    required this.status,
    required this.assignedTo,
    required this.description,
    this.nextFollowUp,
    required this.createdAt,
    required this.history,
    this.referralSource,
    required this.hasInterventionPlan,
  });

  factory SupportCase.fromJson(Map<String, dynamic> json) {
    return SupportCase(
      id: json['id'] as String,
      studentName: json['studentName'] as String,
      studentId: json['studentId'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      supportType: json['supportType'] as String? ?? 'General',
      priority: json['priority'] as String? ?? 'Medium',
      status: json['status'] as String? ?? 'New',
      assignedTo: json['assignedTo'] as String? ?? 'Unassigned',
      description: json['description'] as String? ?? '',
      nextFollowUp: json['nextFollowUp'] != null
          ? DateTime.parse(json['nextFollowUp'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      history: (json['history'] as List<dynamic>? ?? [])
          .map((e) => SupportNote.fromJson(e as Map<String, dynamic>))
          .toList(),
      referralSource: json['referralSource'] as String?,
      hasInterventionPlan: json['hasInterventionPlan'] as bool? ?? false,
    );
  }

  bool get isOverdue {
    if (nextFollowUp == null) return false;
    return nextFollowUp!.isBefore(DateTime.now()) &&
        status != 'Resolved' &&
        status != 'Closed';
  }

  SupportCase copyWith({
    String? id,
    String? studentName,
    String? studentId,
    String? grade,
    String? supportType,
    String? priority,
    String? status,
    String? assignedTo,
    String? description,
    DateTime? nextFollowUp,
    DateTime? createdAt,
    List<SupportNote>? history,
    String? referralSource,
    bool? hasInterventionPlan,
  }) {
    return SupportCase(
      id: id ?? this.id,
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
      grade: grade ?? this.grade,
      supportType: supportType ?? this.supportType,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      description: description ?? this.description,
      nextFollowUp: nextFollowUp ?? this.nextFollowUp,
      createdAt: createdAt ?? this.createdAt,
      history: history ?? this.history,
      referralSource: referralSource ?? this.referralSource,
      hasInterventionPlan: hasInterventionPlan ?? this.hasInterventionPlan,
    );
  }
}
