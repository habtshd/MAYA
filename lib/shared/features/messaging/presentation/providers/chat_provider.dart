import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/features/messaging/data/models/message_model.dart';
import 'package:maya_flutter/shared/features/messaging/data/repositories/chat_repository.dart';

class ChatRoomsState {
  final bool isLoading;
  final List<ChatRoom> rooms;
  final String? error;

  ChatRoomsState({this.isLoading = false, this.rooms = const [], this.error});

  ChatRoomsState copyWith({bool? isLoading, List<ChatRoom>? rooms, String? error}) {
    return ChatRoomsState(
      isLoading: isLoading ?? this.isLoading,
      rooms: rooms ?? this.rooms,
      error: error,
    );
  }
}

class ChatRoomsNotifier extends StateNotifier<ChatRoomsState> {
  final ChatRepository _repo;

  ChatRoomsNotifier(this._repo) : super(ChatRoomsState()) {
    fetchRooms();
  }

  Future<void> fetchRooms() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final rooms = await _repo.getRooms();
      state = state.copyWith(isLoading: false, rooms: rooms);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final chatRoomsProvider = StateNotifierProvider<ChatRoomsNotifier, ChatRoomsState>((ref) {
  return ChatRoomsNotifier(ref.watch(chatRepositoryProvider));
});

class ChatMessagesState {
  final bool isLoading;
  final List<ChatMessage> messages;
  final String? error;

  ChatMessagesState({this.isLoading = false, this.messages = const [], this.error});

  ChatMessagesState copyWith({bool? isLoading, List<ChatMessage>? messages, String? error}) {
    return ChatMessagesState(
      isLoading: isLoading ?? this.isLoading,
      messages: messages ?? this.messages,
      error: error,
    );
  }
}

class ChatMessagesNotifier extends StateNotifier<ChatMessagesState> {
  final ChatRepository _repo;
  final String roomId;

  ChatMessagesNotifier(this._repo, this.roomId) : super(ChatMessagesState()) {
    fetchMessages();
  }

  Future<void> fetchMessages() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final msgs = await _repo.getMessages(roomId);
      state = state.copyWith(isLoading: false, messages: msgs);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendMessage(String text) async {
    try {
      await _repo.sendMessage(roomId, text);
      final newMsg = ChatMessage(id: DateTime.now().toString(), roomId: roomId, senderId: 'me', text: text, timestamp: 'Now', isMe: true, read: true);
      state = state.copyWith(messages: [...state.messages, newMsg]);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final chatMessagesProvider = StateNotifierProvider.family<ChatMessagesNotifier, ChatMessagesState, String>((ref, roomId) {
  return ChatMessagesNotifier(ref.watch(chatRepositoryProvider), roomId);
});
