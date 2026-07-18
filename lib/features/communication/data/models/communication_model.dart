class Conversation {
  final String id;
  final String name;
  final String avatarUrl;
  final String type; // Direct, Group, Announcement
  final String lastMessageText;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isPinned;
  final bool isOnline;
  final List<Participant> participants;

  const Conversation({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.type,
    required this.lastMessageText,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.isPinned,
    required this.isOnline,
    required this.participants,
  });

  Conversation copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    String? type,
    String? lastMessageText,
    DateTime? lastMessageTime,
    int? unreadCount,
    bool? isPinned,
    bool? isOnline,
    List<Participant>? participants,
  }) {
    return Conversation(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      type: type ?? this.type,
      lastMessageText: lastMessageText ?? this.lastMessageText,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      isPinned: isPinned ?? this.isPinned,
      isOnline: isOnline ?? this.isOnline,
      participants: participants ?? this.participants,
    );
  }
}

class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final String status; // Sent, Delivered, Read, Failed
  final bool isMe;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.status,
    required this.isMe,
  });

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? text,
    DateTime? timestamp,
    String? status,
    bool? isMe,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      isMe: isMe ?? this.isMe,
    );
  }
}

class Participant {
  final String id;
  final String name;
  final String avatarUrl;
  final String role; // Admin, Teacher, Parent, Student, Therapist
  final bool isOnline;

  const Participant({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.role,
    required this.isOnline,
  });
}
