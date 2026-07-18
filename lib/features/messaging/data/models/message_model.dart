class ChatMessage {
  final String id;
  final String roomId;
  final String senderId;
  final String text;
  final String timestamp;
  final bool isMe;
  final bool read;

  ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.isMe,
    required this.read,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      roomId: json['roomId'] as String,
      senderId: json['senderId'] as String,
      text: json['text'] as String,
      timestamp: json['timestamp'] as String,
      isMe: json['isMe'] as bool? ?? false,
      read: json['read'] as bool? ?? true,
    );
  }
}

class ChatRoom {
  final String id;
  final String name;
  final String? lastMessage;
  final String? lastMessageTime;
  final int unreadCount;
  final bool isGroup;

  ChatRoom({
    required this.id,
    required this.name,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.isGroup = false,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] as String,
      name: json['name'] as String,
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: json['lastMessageTime'] as String?,
      unreadCount: json['unreadCount'] as int? ?? 0,
      isGroup: json['isGroup'] as bool? ?? false,
    );
  }
}
