import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/ai_conversation_model.dart';
import '../models/ai_insight_model.dart';
import '../models/ai_history_model.dart';
import '../models/ai_tool_model.dart';

final mayaAiRepositoryProvider = Provider<MayaAiRepository>((ref) {
  final dio = ref.watch(apiClientProvider);
  return MayaAiRepository(dio);
});

class MayaAiRepository {
  final Dio _dio;

  MayaAiRepository(this._dio);

  // ─── Conversations ────────────────────────────────────────────────────────

  Future<List<AiConversation>> getConversations() async {
    final response = await _dio.get('/ai/conversations');
    final list = response.data as List? ?? [];
    return list.map((e) => AiConversation.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AiConversation> createConversation(String title) async {
    final response = await _dio.post('/ai/conversations', data: {'title': title});
    return AiConversation.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> renameConversation(String id, String newTitle) async {
    await _dio.patch('/ai/conversations/$id', data: {'title': newTitle});
  }

  Future<void> deleteConversation(String id) async {
    await _dio.delete('/ai/conversations/$id');
  }

  // ─── Messages ─────────────────────────────────────────────────────────────

  Future<List<AiMessage>> getMessages(String conversationId) async {
    final response = await _dio.get('/ai/conversations/$conversationId/messages');
    final list = response.data as List? ?? [];
    return list.map((e) => AiMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AiMessage> sendMessage(String conversationId, String content) async {
    final response = await _dio.post(
      '/ai/conversations/$conversationId/messages',
      data: {'content': content, 'role': 'user'},
    );
    return AiMessage.fromJson(response.data as Map<String, dynamic>);
  }

  // ─── Insights ─────────────────────────────────────────────────────────────

  Future<List<AiInsight>> getInsights() async {
    final response = await _dio.get('/ai/insights');
    final list = response.data as List? ?? [];
    return list.map((e) => AiInsight.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> dismissInsight(String id) async {
    await _dio.patch('/ai/insights/$id', data: {'status': 'dismissed'});
  }

  // ─── Tools ────────────────────────────────────────────────────────────────

  Future<AiToolResult> executeAiTool(String toolId, Map<String, String> input) async {
    final response = await _dio.post('/ai/tools/$toolId/run', data: {'input': input});
    return AiToolResult.fromJson(response.data as Map<String, dynamic>);
  }

  // ─── History ──────────────────────────────────────────────────────────────

  Future<List<AiHistoryEntry>> getHistory({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get(
      '/ai/history',
      queryParameters: {'page': page, 'pageSize': pageSize},
    );
    final list = response.data as List? ?? [];
    return list.map((e) => AiHistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ─── Feedback ─────────────────────────────────────────────────────────────

  Future<void> submitFeedback({
    required String messageId,
    required int rating,
    String? feedbackText,
    bool reportInaccurate = false,
  }) async {
    await _dio.post('/ai/feedback', data: {
      'messageId': messageId,
      'rating': rating,
      'feedbackText': feedbackText,
      'reportInaccurate': reportInaccurate,
    });
  }

  // ─── System Status ────────────────────────────────────────────────────────

  Future<AiSystemStatus> getSystemStatus() async {
    final response = await _dio.get('/ai/status');
    return AiSystemStatus.fromJson(response.data as Map<String, dynamic>);
  }
}
