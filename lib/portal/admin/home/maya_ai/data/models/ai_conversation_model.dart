class AiConversation {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;
  final int messageCount;
  final String? lastMessagePreview;

  const AiConversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    required this.messageCount,
    this.lastMessagePreview,
  });

  AiConversation copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
    int? messageCount,
    String? lastMessagePreview,
  }) {
    return AiConversation(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      messageCount: messageCount ?? this.messageCount,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
    );
  }

  factory AiConversation.fromJson(Map<String, dynamic> json) {
    return AiConversation(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'New Conversation',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      userId: json['userId'] as String? ?? '',
      messageCount: (json['messageCount'] as num?)?.toInt() ?? 0,
      lastMessagePreview: json['lastMessagePreview'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'userId': userId,
        'messageCount': messageCount,
        'lastMessagePreview': lastMessagePreview,
      };
}

enum AiMessageRole { user, assistant, system }

enum AiMessageStatus { sending, sent, failed }

class AiMessage {
  final String id;
  final String conversationId;
  final AiMessageRole role;
  final String content;
  final DateTime timestamp;
  final AiMessageStatus status;
  final int? feedbackRating; // 1 = helpful, -1 = not helpful, null = no feedback
  final String? feedbackText;

  const AiMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.timestamp,
    required this.status,
    this.feedbackRating,
    this.feedbackText,
  });

  AiMessage copyWith({
    String? id,
    String? conversationId,
    AiMessageRole? role,
    String? content,
    DateTime? timestamp,
    AiMessageStatus? status,
    int? feedbackRating,
    String? feedbackText,
  }) {
    return AiMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      feedbackRating: feedbackRating ?? this.feedbackRating,
      feedbackText: feedbackText ?? this.feedbackText,
    );
  }

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role'] as String? ?? 'user';
    AiMessageRole role;
    switch (roleStr) {
      case 'assistant':
        role = AiMessageRole.assistant;
        break;
      case 'system':
        role = AiMessageRole.system;
        break;
      default:
        role = AiMessageRole.user;
    }

    final statusStr = json['status'] as String? ?? 'sent';
    AiMessageStatus status;
    switch (statusStr) {
      case 'sending':
        status = AiMessageStatus.sending;
        break;
      case 'failed':
        status = AiMessageStatus.failed;
        break;
      default:
        status = AiMessageStatus.sent;
    }

    return AiMessage(
      id: json['id'] as String? ?? '',
      conversationId: json['conversationId'] as String? ?? '',
      role: role,
      content: json['content'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      status: status,
      feedbackRating: (json['feedbackRating'] as num?)?.toInt(),
      feedbackText: json['feedbackText'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'role': role.name,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        'feedbackRating': feedbackRating,
        'feedbackText': feedbackText,
      };
}
