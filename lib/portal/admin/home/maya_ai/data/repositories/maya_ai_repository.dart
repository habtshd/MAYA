import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_conversation_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_insight_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_history_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_tool_model.dart';
import 'package:maya_flutter/core/network/mock_maya_ai_data.dart';

final mayaAiRepositoryProvider = Provider<MayaAiRepository>((ref) {
  return MayaAiRepository();
});

class MayaAiRepository {
  MayaAiRepository();

  Future<List<Map<String, dynamic>>> _getRawData(String key, dynamic mockSeed) async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(mockSeed));
      raw = prefs.getString(key);
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }
  
  Future<Map<String, dynamic>> _getRawDataMap(String key, dynamic mockSeed) async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(mockSeed));
      raw = prefs.getString(key);
    }
    return (jsonDecode(raw!) as Map).cast<String, dynamic>();
  }

  Future<void> _saveRawData(String key, dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  // ─── Conversations ────────────────────────────────────────────────────────

  Future<List<AiConversation>> getConversations() async {
    final data = await _getRawData('maya_ai_conversations', mockAiConversations);
    return data.map((e) => AiConversation.fromJson(e)).toList();
  }

  Future<AiConversation> createConversation(String title) async {
    final data = await _getRawData('maya_ai_conversations', mockAiConversations);
    final newConv = {
      'id': 'CONV-${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'messageCount': 0,
      'contextTags': <String>[],
    };
    data.add(newConv);
    await _saveRawData('maya_ai_conversations', data);
    return AiConversation.fromJson(newConv);
  }

  Future<void> renameConversation(String id, String newTitle) async {
    final data = await _getRawData('maya_ai_conversations', mockAiConversations);
    final index = data.indexWhere((c) => c['id'] == id);
    if (index != -1) {
      data[index]['title'] = newTitle;
      data[index]['updatedAt'] = DateTime.now().toIso8601String();
      await _saveRawData('maya_ai_conversations', data);
    }
  }

  Future<void> deleteConversation(String id) async {
    final data = await _getRawData('maya_ai_conversations', mockAiConversations);
    data.removeWhere((c) => c['id'] == id);
    await _saveRawData('maya_ai_conversations', data);
    
    final messagesMap = await _getRawDataMap('maya_ai_messages', mockAiMessages);
    if (messagesMap.containsKey(id)) {
      messagesMap.remove(id);
      await _saveRawData('maya_ai_messages', messagesMap);
    }
  }

  // ─── Messages ─────────────────────────────────────────────────────────────

  Future<List<AiMessage>> getMessages(String conversationId) async {
    final messagesMap = await _getRawDataMap('maya_ai_messages', mockAiMessages);
    final list = messagesMap[conversationId] as List? ?? [];
    return list.map((e) => AiMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AiMessage> sendMessage(String conversationId, String content) async {
    final messagesMap = await _getRawDataMap('maya_ai_messages', mockAiMessages);
    final list = (messagesMap[conversationId] as List?)?.cast<Map<String, dynamic>>() ?? [];
    
    final newUserMsg = {
      'id': 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      'conversationId': conversationId,
      'role': 'user',
      'content': content,
      'timestamp': DateTime.now().toIso8601String(),
    };
    list.add(newUserMsg);
    
    final newAiMsg = {
      'id': 'MSG-${DateTime.now().millisecondsSinceEpoch + 1}',
      'conversationId': conversationId,
      'role': 'ai',
      'content': 'I am Maya, your local assistant. I have logged your message: "$content"',
      'timestamp': DateTime.now().add(const Duration(seconds: 1)).toIso8601String(),
    };
    list.add(newAiMsg);
    
    messagesMap[conversationId] = list;
    await _saveRawData('maya_ai_messages', messagesMap);
    
    final convData = await _getRawData('maya_ai_conversations', mockAiConversations);
    final convIndex = convData.indexWhere((c) => c['id'] == conversationId);
    if (convIndex != -1) {
      convData[convIndex]['messageCount'] = (convData[convIndex]['messageCount'] as int) + 2;
      convData[convIndex]['updatedAt'] = DateTime.now().toIso8601String();
      await _saveRawData('maya_ai_conversations', convData);
    }

    return AiMessage.fromJson(newAiMsg);
  }

  // ─── Insights ─────────────────────────────────────────────────────────────

  Future<List<AiInsight>> getInsights() async {
    final data = await _getRawData('maya_ai_insights', mockAiInsights);
    return data.where((i) => i['status'] != 'dismissed').map((e) => AiInsight.fromJson(e)).toList();
  }

  Future<void> dismissInsight(String id) async {
    final data = await _getRawData('maya_ai_insights', mockAiInsights);
    final index = data.indexWhere((i) => i['id'] == id);
    if (index != -1) {
      data[index]['status'] = 'dismissed';
      await _saveRawData('maya_ai_insights', data);
    }
  }

  // ─── Tools ────────────────────────────────────────────────────────────────

  Future<AiToolResult> executeAiTool(String toolId, Map<String, String> input) async {
    return AiToolResult.fromJson({
      'success': true,
      'message': 'Tool $toolId executed locally with input.',
      'data': input
    });
  }

  // ─── History ──────────────────────────────────────────────────────────────

  Future<List<AiHistoryEntry>> getHistory({int page = 1, int pageSize = 20}) async {
    final data = await _getRawData('maya_ai_history', mockAiHistory);
    return data.map((e) => AiHistoryEntry.fromJson(e)).toList();
  }

  // ─── Feedback ─────────────────────────────────────────────────────────────

  Future<void> submitFeedback({
    required String messageId,
    required int rating,
    String? feedbackText,
    bool reportInaccurate = false,
  }) async {
    // Fire and forget, no local persistence needed for mock feedback
  }

  // ─── System Status ────────────────────────────────────────────────────────

  Future<AiSystemStatus> getSystemStatus() async {
    return AiSystemStatus.fromJson(mockAiSystemStatus);
  }
}
