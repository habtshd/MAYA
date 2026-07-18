import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../../core/network/api_client.dart';
import '../models/message_model.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/storage/secure_storage_service.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  final storage = ref.watch(secureStorageProvider);
  return ChatRepository(dio, storage);
});

class ChatRepository {
  final Dio _dio;
  final SecureStorageService _storage;
  WebSocketChannel? _channel;

  ChatRepository(this._dio, this._storage);

  Future<List<ChatRoom>> getRooms() async {
    try {
      final response = await _dio.get('/messages/rooms');
      return (response.data as List).map((x) => ChatRoom.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<ChatMessage>> getMessages(String roomId) async {
    try {
      final response = await _dio.get('/messages/$roomId');
      return (response.data as List).map((x) => ChatMessage.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> sendMessage(String roomId, String text) async {
    try {
      await _dio.post('/messages/$roomId', data: {'text': text});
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
