import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_conversation_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/repositories/maya_ai_repository.dart';

class MayaAiChatState {
  final bool isLoadingConversations;
  final bool isLoadingMessages;
  final bool isTyping;
  final List<AiConversation> conversations;
  final AiConversation? selectedConversation;
  final List<AiMessage> messages;
  final String? error;

  const MayaAiChatState({
    this.isLoadingConversations = false,
    this.isLoadingMessages = false,
    this.isTyping = false,
    this.conversations = const [],
    this.selectedConversation,
    this.messages = const [],
    this.error,
  });

  MayaAiChatState copyWith({
    bool? isLoadingConversations,
    bool? isLoadingMessages,
    bool? isTyping,
    List<AiConversation>? conversations,
    AiConversation? selectedConversation,
    List<AiMessage>? messages,
    String? error,
  }) {
    return MayaAiChatState(
      isLoadingConversations: isLoadingConversations ?? this.isLoadingConversations,
      isLoadingMessages: isLoadingMessages ?? this.isLoadingMessages,
      isTyping: isTyping ?? this.isTyping,
      conversations: conversations ?? this.conversations,
      selectedConversation: selectedConversation ?? this.selectedConversation,
      messages: messages ?? this.messages,
      error: error,
    );
  }
}

class MayaAiChatNotifier extends StateNotifier<MayaAiChatState> {
  final MayaAiRepository _repository;

  MayaAiChatNotifier(this._repository) : super(const MayaAiChatState()) {
    loadConversations();
  }

  Future<void> loadConversations() async {
    state = state.copyWith(isLoadingConversations: true, error: null);
    try {
      final list = await _repository.getConversations();
      // Select the first conversation if none selected
      AiConversation? selected = state.selectedConversation;
      if (selected == null && list.isNotEmpty) {
        selected = list.first;
      }
      state = state.copyWith(
        isLoadingConversations: false,
        conversations: list,
        selectedConversation: selected,
      );
      if (selected != null) {
        await loadMessages(selected.id);
      }
    } catch (e) {
      state = state.copyWith(isLoadingConversations: false, error: e.toString());
    }
  }

  Future<void> selectConversation(AiConversation conversation) async {
    if (state.selectedConversation?.id == conversation.id) return;
    state = state.copyWith(selectedConversation: conversation);
    await loadMessages(conversation.id);
  }

  Future<void> loadMessages(String conversationId) async {
    state = state.copyWith(isLoadingMessages: true, error: null);
    try {
      final msgs = await _repository.getMessages(conversationId);
      state = state.copyWith(isLoadingMessages: false, messages: msgs);
    } catch (e) {
      state = state.copyWith(isLoadingMessages: false, error: e.toString());
    }
  }

  Future<void> createNewConversation({String title = 'New Conversation'}) async {
    state = state.copyWith(isLoadingConversations: true, error: null);
    try {
      final newConv = await _repository.createConversation(title);
      final updatedList = [newConv, ...state.conversations];
      state = state.copyWith(
        isLoadingConversations: false,
        conversations: updatedList,
        selectedConversation: newConv,
        messages: [],
      );
    } catch (e) {
      state = state.copyWith(isLoadingConversations: false, error: e.toString());
    }
  }

  Future<void> deleteConversation(String id) async {
    try {
      await _repository.deleteConversation(id);
      final updatedList = state.conversations.where((c) => c.id != id).toList();
      AiConversation? nextSelect = state.selectedConversation;
      List<AiMessage> nextMsgs = state.messages;

      if (state.selectedConversation?.id == id) {
        nextSelect = updatedList.isNotEmpty ? updatedList.first : null;
        nextMsgs = [];
      }
      state = state.copyWith(
        conversations: updatedList,
        selectedConversation: nextSelect,
        messages: nextMsgs,
      );
      if (nextSelect != null && nextMsgs.isEmpty) {
        await loadMessages(nextSelect.id);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> renameConversation(String id, String newTitle) async {
    try {
      await _repository.renameConversation(id, newTitle);
      final updatedList = state.conversations.map((c) {
        if (c.id == id) return c.copyWith(title: newTitle);
        return c;
      }).toList();
      AiConversation? selected = state.selectedConversation;
      if (selected?.id == id) {
        selected = selected?.copyWith(title: newTitle);
      }
      state = state.copyWith(conversations: updatedList, selectedConversation: selected);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final conv = state.selectedConversation;
    if (conv == null) return;

    final tempMsgId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMsg = AiMessage(
      id: tempMsgId,
      conversationId: conv.id,
      role: AiMessageRole.user,
      content: text,
      timestamp: DateTime.now(),
      status: AiMessageStatus.sending,
    );

    // Optimistic add user message & set typing indicator
    state = state.copyWith(
      messages: [...state.messages, tempMsg],
      isTyping: true,
      error: null,
    );

    try {
      // Send message to repository (which returns the user message and triggers AI response in background/mock)
      final sentMsg = await _repository.sendMessage(conv.id, text);
      
      // Update the temp message with the actual sent user message
      var currentMsgs = state.messages.map((m) => m.id == tempMsgId ? sentMsg : m).toList();
      state = state.copyWith(messages: currentMsgs);

      // Now wait/fetch the AI response
      await Future.delayed(const Duration(milliseconds: 1200));
      final updatedMsgs = await _repository.getMessages(conv.id);
      state = state.copyWith(messages: updatedMsgs, isTyping: false);
    } catch (e) {
      // Mark as failed
      final failedMsgs = state.messages.map((m) {
        if (m.id == tempMsgId) return m.copyWith(status: AiMessageStatus.failed);
        return m;
      }).toList();
      state = state.copyWith(messages: failedMsgs, isTyping: false, error: e.toString());
    }
  }

  Future<void> retryMessage(AiMessage failedMessage) async {
    // Remove failed message and re-send
    final filtered = state.messages.where((m) => m.id != failedMessage.id).toList();
    state = state.copyWith(messages: filtered);
    await sendMessage(failedMessage.content);
  }

  Future<void> submitFeedback(AiMessage message, int rating, {String? feedbackText, bool reportInaccurate = false}) async {
    try {
      await _repository.submitFeedback(
        messageId: message.id,
        rating: rating,
        feedbackText: feedbackText,
        reportInaccurate: reportInaccurate,
      );
      final updatedMsgs = state.messages.map((m) {
        if (m.id == message.id) {
          return m.copyWith(feedbackRating: rating, feedbackText: feedbackText);
        }
        return m;
      }).toList();
      state = state.copyWith(messages: updatedMsgs);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final mayaAiChatProvider = StateNotifierProvider<MayaAiChatNotifier, MayaAiChatState>((ref) {
  final repo = ref.watch(mayaAiRepositoryProvider);
  return MayaAiChatNotifier(repo);
});
