enum AiInsightPriority { high, medium, low }

enum AiInsightStatus { newInsight, reviewed, dismissed, actioned }

enum AiInsightCategory {
  attendance,
  academic,
  financial,
  intervention,
  staff,
  operations,
  compliance,
}

class AiInsight {
  final String id;
  final String title;
  final String explanation;
  final AiInsightPriority priority;
  final String? relatedEntity; // student name, class, group
  final DateTime dateGenerated;
  final String recommendedAction;
  final AiInsightStatus status;
  final AiInsightCategory category;

  const AiInsight({
    required this.id,
    required this.title,
    required this.explanation,
    required this.priority,
    this.relatedEntity,
    required this.dateGenerated,
    required this.recommendedAction,
    required this.status,
    required this.category,
  });

  AiInsight copyWith({
    String? id,
    String? title,
    String? explanation,
    AiInsightPriority? priority,
    String? relatedEntity,
    DateTime? dateGenerated,
    String? recommendedAction,
    AiInsightStatus? status,
    AiInsightCategory? category,
  }) {
    return AiInsight(
      id: id ?? this.id,
      title: title ?? this.title,
      explanation: explanation ?? this.explanation,
      priority: priority ?? this.priority,
      relatedEntity: relatedEntity ?? this.relatedEntity,
      dateGenerated: dateGenerated ?? this.dateGenerated,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      status: status ?? this.status,
      category: category ?? this.category,
    );
  }

  factory AiInsight.fromJson(Map<String, dynamic> json) {
    AiInsightPriority priority;
    switch (json['priority'] as String? ?? 'medium') {
      case 'high':
        priority = AiInsightPriority.high;
        break;
      case 'low':
        priority = AiInsightPriority.low;
        break;
      default:
        priority = AiInsightPriority.medium;
    }

    AiInsightStatus status;
    switch (json['status'] as String? ?? 'new') {
      case 'reviewed':
        status = AiInsightStatus.reviewed;
        break;
      case 'dismissed':
        status = AiInsightStatus.dismissed;
        break;
      case 'actioned':
        status = AiInsightStatus.actioned;
        break;
      default:
        status = AiInsightStatus.newInsight;
    }

    AiInsightCategory category;
    switch (json['category'] as String? ?? 'academic') {
      case 'attendance':
        category = AiInsightCategory.attendance;
        break;
      case 'financial':
        category = AiInsightCategory.financial;
        break;
      case 'intervention':
        category = AiInsightCategory.intervention;
        break;
      case 'staff':
        category = AiInsightCategory.staff;
        break;
      case 'operations':
        category = AiInsightCategory.operations;
        break;
      case 'compliance':
        category = AiInsightCategory.compliance;
        break;
      default:
        category = AiInsightCategory.academic;
    }

    return AiInsight(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      priority: priority,
      relatedEntity: json['relatedEntity'] as String?,
      dateGenerated: json['dateGenerated'] != null
          ? DateTime.tryParse(json['dateGenerated'] as String) ?? DateTime.now()
          : DateTime.now(),
      recommendedAction: json['recommendedAction'] as String? ?? '',
      status: status,
      category: category,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'explanation': explanation,
        'priority': priority.name,
        'relatedEntity': relatedEntity,
        'dateGenerated': dateGenerated.toIso8601String(),
        'recommendedAction': recommendedAction,
        'status': status.name,
        'category': category.name,
      };
}
