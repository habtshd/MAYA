import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/communication/data/models/communication_model.dart';

class CommunicationsRepository {
  final List<Conversation> _mockConversations = [
    Conversation(
      id: 'C-001',
      name: 'Dr. Sarah Smith',
      avatarUrl: '',
      type: 'Direct',
      lastMessageText: 'Can we schedule a meeting next week?',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      isPinned: true,
      isOnline: true,
      participants: const [
        Participant(id: 'U-001', name: 'Dr. Sarah Smith', avatarUrl: '', role: 'Therapist', isOnline: true),
      ],
    ),
    Conversation(
      id: 'C-002',
      name: 'Grade 10 Teachers',
      avatarUrl: '',
      type: 'Group',
      lastMessageText: 'The new syllabus has been uploaded.',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 0,
      isPinned: false,
      isOnline: false,
      participants: const [
        Participant(id: 'U-002', name: 'Michael Johnson', avatarUrl: '', role: 'Teacher', isOnline: false),
        Participant(id: 'U-003', name: 'Emily Davis', avatarUrl: '', role: 'Teacher', isOnline: true),
      ],
    ),
    Conversation(
      id: 'C-003',
      name: 'All Parents Announcement',
      avatarUrl: '',
      type: 'Announcement',
      lastMessageText: 'Reminder: School closed this Friday.',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
      unreadCount: 0,
      isPinned: true,
      isOnline: false,
      participants: const [],
    ),
  ];

  final Map<String, List<Message>> _mockMessages = {
    'C-001': [
      Message(id: 'M-101', conversationId: 'C-001', senderId: 'ME', text: 'Hello Sarah, did you get the report?', timestamp: DateTime.now().subtract(const Duration(days: 1)), status: 'Read', isMe: true),
      Message(id: 'M-102', conversationId: 'C-001', senderId: 'U-001', text: 'Yes, I received it. It looks good.', timestamp: DateTime.now().subtract(const Duration(minutes: 10)), status: 'Read', isMe: false),
      Message(id: 'M-103', conversationId: 'C-001', senderId: 'U-001', text: 'Can we schedule a meeting next week?', timestamp: DateTime.now().subtract(const Duration(minutes: 5)), status: 'Delivered', isMe: false),
    ],
    'C-002': [
      Message(id: 'M-201', conversationId: 'C-002', senderId: 'U-002', text: 'The new syllabus has been uploaded.', timestamp: DateTime.now().subtract(const Duration(hours: 2)), status: 'Read', isMe: false),
    ],
    'C-003': [
      Message(id: 'M-301', conversationId: 'C-003', senderId: 'ME', text: 'Reminder: School closed this Friday.', timestamp: DateTime.now().subtract(const Duration(days: 1)), status: 'Sent', isMe: true),
    ],
  };

  // We use streams to simulate real-time updates without a backend
  final _conversationsController = StreamController<List<Conversation>>.broadcast();
  final _messagesControllers = <String, StreamController<List<Message>>>{};

  CommunicationsRepository() {
    // Initial emit
    Future.microtask(() => _conversationsController.add(_mockConversations));
  }

  Stream<List<Conversation>> getConversationsStream() async* {
    yield List.from(_mockConversations);
    yield* _conversationsController.stream;
  }

  Stream<List<Message>> getMessagesStream(String conversationId) async* {
    if (!_messagesControllers.containsKey(conversationId)) {
      _messagesControllers[conversationId] = StreamController<List<Message>>.broadcast();
    }
    yield List.from(_mockMessages[conversationId] ?? []);
    yield* _messagesControllers[conversationId]!.stream;
  }

  Future<void> loadConversations() async {
    _conversationsController.add(List.from(_mockConversations));
  }

  Future<void> sendMessage(String conversationId, String text) async {
    final newMessage = Message(
      id: 'M-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: 'ME',
      text: text,
      timestamp: DateTime.now(),
      status: 'Sent',
      isMe: true,
    );

    if (!_mockMessages.containsKey(conversationId)) {
      _mockMessages[conversationId] = [];
    }
    
    _mockMessages[conversationId]!.add(newMessage);
    if (_messagesControllers.containsKey(conversationId)) {
      _messagesControllers[conversationId]!.add(List.from(_mockMessages[conversationId]!));
    }

    // Update conversation last message
    final index = _mockConversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      _mockConversations[index] = _mockConversations[index].copyWith(
        lastMessageText: text,
        lastMessageTime: newMessage.timestamp,
      );
      // Sort so newest is at the top, respecting pinned status
      _mockConversations.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return b.lastMessageTime.compareTo(a.lastMessageTime);
      });
      _conversationsController.add(List.from(_mockConversations));
    }

    // Simulate network delay and delivery status update
    Future.delayed(const Duration(seconds: 1), () {
      final msgIndex = _mockMessages[conversationId]!.indexWhere((m) => m.id == newMessage.id);
      if (msgIndex != -1) {
        _mockMessages[conversationId]![msgIndex] = _mockMessages[conversationId]![msgIndex].copyWith(status: 'Delivered');
        if (_messagesControllers.containsKey(conversationId)) {
          _messagesControllers[conversationId]!.add(List.from(_mockMessages[conversationId]!));
        }
      }
    });
  }

  Future<void> markConversationAsRead(String conversationId) async {
    final index = _mockConversations.indexWhere((c) => c.id == conversationId);
    if (index != -1 && _mockConversations[index].unreadCount > 0) {
      _mockConversations[index] = _mockConversations[index].copyWith(unreadCount: 0);
      _conversationsController.add(List.from(_mockConversations));
    }
  }

  void dispose() {
    _conversationsController.close();
    for (var controller in _messagesControllers.values) {
      controller.close();
    }
  }
}

final communicationsRepositoryProvider = Provider<CommunicationsRepository>((ref) {
  final repo = CommunicationsRepository();
  ref.onDispose(() => repo.dispose());
  return repo;
});
