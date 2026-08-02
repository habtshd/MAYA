import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:maya_flutter/shared/features/messaging/data/models/message_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/storage/secure_storage_service.dart';
import 'package:maya_flutter/core/network/mock_data.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return ChatRepository(storage);
});

class ChatRepository {
  final SecureStorageService _storage;
  WebSocketChannel? _channel;

  ChatRepository(this._storage);

  Future<List<Map<String, dynamic>>> _getRawRooms() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('chat_rooms_data');
    if (raw == null) {
      await prefs.setString('chat_rooms_data', jsonEncode(mockChatRoomsList));
      raw = prefs.getString('chat_rooms_data');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, List<dynamic>>> _getRawMessagesMap() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('chat_messages_data');
    if (raw == null) {
      await prefs.setString('chat_messages_data', jsonEncode(mockChatMessagesMap));
      raw = prefs.getString('chat_messages_data');
    }
    return (jsonDecode(raw!) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as List));
  }

  Future<void> _saveRawMessagesMap(Map<String, List<dynamic>> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chat_messages_data', jsonEncode(map));
  }

  Future<List<ChatRoom>> getRooms() async {
    try {
      final data = await _getRawRooms();
      return data.map((x) => ChatRoom.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<ChatMessage>> getMessages(String roomId) async {
    try {
      final map = await _getRawMessagesMap();
      final messages = map[roomId] ?? [];
      return messages.map((x) => ChatMessage.fromJson(x as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> sendMessage(String roomId, String text) async {
    try {
      final map = await _getRawMessagesMap();
      
      final newMessage = {
        'id': 'msg${DateTime.now().millisecondsSinceEpoch}',
        'roomId': roomId,
        'sender': 'CurrentUser', // Local mock sender
        'text': text,
        'timestamp': 'Just now',
        'read': true,
      };

      if (!map.containsKey(roomId)) {
        map[roomId] = [];
      }
      map[roomId]!.add(newMessage);
      
      await _saveRawMessagesMap(map);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Stream<ChatMessage> connectWebSocket() async* {
    try {
      final token = await _storage.readToken();
      // Dummy URL - replace with real WS endpoint
      _channel = WebSocketChannel.connect(Uri.parse('ws://api.maya.app/chat?token=$token'));
      await for (final message in _channel!.stream) {
        final decoded = jsonDecode(message);
        yield ChatMessage.fromJson(decoded);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  void disconnect() {
    _channel?.sink.close();
  }
}
