import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_history_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_chat_provider.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_status_provider.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_message_bubble.dart';

class AiChatPanel extends ConsumerStatefulWidget {
  final VoidCallback? onOpenSidebar;

  const AiChatPanel({super.key, this.onOpenSidebar});

  @override
  ConsumerState<AiChatPanel> createState() => _AiChatPanelState();
}

class _AiChatPanelState extends ConsumerState<AiChatPanel> {
  final TextEditingController _composerController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    _composerController.clear();
    ref.read(mayaAiChatProvider.notifier).sendMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _sendQuickQuery(String text) {
    ref.read(mayaAiChatProvider.notifier).sendMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(mayaAiChatProvider);
    final statusState = ref.watch(mayaAiStatusProvider);
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    // Listen for new messages to auto-scroll
    ref.listen(mayaAiChatProvider, (previous, next) {
      if (next.messages.length > (previous?.messages.length ?? 0) || next.isTyping != previous?.isTyping) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    });

    final currentConv = chatState.selectedConversation;
    final isOffline = statusState.status?.engineStatus.type == AiEngineStatusType.offline ||
        statusState.status?.engineStatus.type == AiEngineStatusType.error;

    return Column(
      children: [
        // Top Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (!isDesktop && widget.onOpenSidebar != null) ...[
                    IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: widget.onOpenSidebar,
                      tooltip: 'Conversations',
                    ),
                    const SizedBox(width: 8),
                  ],
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Transform.translate(
                        offset: const Offset(0, 4.0),
                        child: Transform.scale(
                          scale: 2.8,
                          child: Image.asset(
                            'assets/images/mayaai_logo.png',
                            width: 20,
                            height: 20,
                            filterQuality: FilterQuality.high,
                            isAntiAlias: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentConv?.title ?? 'MayaAI Chat',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isOffline ? Colors.red : Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isOffline ? 'Engine Offline / Degraded' : 'Engine Connected · Real-Time School Context',
                            style: TextStyle(
                              fontSize: 11,
                              color: isOffline ? Colors.red : theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              if (currentConv != null)
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 20),
                      tooltip: 'Reload messages',
                      onPressed: () => ref.read(mayaAiChatProvider.notifier).loadMessages(currentConv.id),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                      tooltip: 'Clear Conversation',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Clear conversation messages?'),
                            content: const Text('This will delete all messages in this conversation.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                onPressed: () {
                                  ref.read(mayaAiChatProvider.notifier).deleteConversation(currentConv.id);
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
            ],
          ),
        ),

        // Engine Offline Warning Banner
        if (isOffline)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.red.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'MayaAI Engine connection is degraded. Responses may fallback to local school database cache.',
                    style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w500),
                  ),
                ),
                TextButton(
                  onPressed: () => ref.read(mayaAiStatusProvider.notifier).checkStatus(),
                  child: const Text('Retry Connection', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

        // Messages area or Empty State
        Expanded(
          child: chatState.isLoadingMessages
              ? const Center(child: CircularProgressIndicator())
              : chatState.messages.isEmpty
                  ? _buildEmptyState(context, theme)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(20),
                      itemCount: chatState.messages.length + (chatState.isTyping ? 1 : 0),
                      itemBuilder: (ctx, index) {
                        if (index == chatState.messages.length) {
                          return _buildTypingIndicator(theme);
                        }
                        final msg = chatState.messages[index];
                        return AiMessageBubble(
                          message: msg,
                          onRetry: () => ref.read(mayaAiChatProvider.notifier).retryMessage(msg),
                          onFeedback: (rating) => ref.read(mayaAiChatProvider.notifier).submitFeedback(msg, rating),
                        );
                      },
                    ),
        ),

        // Composer Bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15))),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _composerController,
                        maxLines: 4,
                        minLines: 1,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: currentConv == null
                              ? 'Create or select a conversation to ask MayaAI...'
                              : 'Ask MayaAI about student trends, grades, attendance, or operations...',
                          hintStyle: const TextStyle(fontSize: 13),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (chatState.isTyping)
                      IconButton(
                        icon: const Icon(Icons.stop_circle_outlined, color: Colors.red, size: 32),
                        tooltip: 'Stop generation',
                        onPressed: () {
                          // Stop generation UI state
                        },
                      )
                    else
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFFDB8750),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 20),
                          tooltip: 'Send message',
                          onPressed: currentConv == null ? null : _sendMessage,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MayaAI strictly enforces role-based access to protect student privacy.',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                      ),
                    ),
                    if (chatState.error != null)
                      Text(
                        chatState.error!,
                        style: const TextStyle(fontSize: 11, color: Colors.red),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypingIndicator(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Transform.translate(
                offset: const Offset(0, 4.0),
                child: Transform.scale(
                  scale: 2.8,
                  child: Image.asset(
                    'assets/images/mayaai_logo.png',
                    width: 20,
                    height: 20,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF3B82F6)),
                ),
                const SizedBox(width: 10),
                Text(
                  'MayaAI is analyzing real-time school metrics...',
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    final quickQueries = [
      'Summarize Grade 6 Mathematics performance shift this term.',
      'Which students have attendance below 85% in the last 14 days?',
      'Show me overdue tuition payments and recommended follow-up actions.',
      'Are there any teacher report submission delays needing attention?',
      'Give me an executive summary of staff coverage and open HR cases.',
      'Suggest an intervention plan for students failing two or more subjects.',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Transform.translate(
                    offset: const Offset(0, 8.0),
                    child: Transform.scale(
                      scale: 2.5,
                      child: Image.asset(
                        'assets/images/mayaai_logo.png',
                        width: 56,
                        height: 56,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome to MayaAI Workspace',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your intelligent co-pilot for international school operations, academics, and safeguarding. Ask anything below or choose a suggested diagnostic prompt.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Suggested Diagnostic Queries:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: quickQueries.map((query) {
                  return ActionChip(
                    avatar: const Icon(Icons.tips_and_updates_outlined, size: 16, color: Color(0xFF3B82F6)),
                    label: Text(query, style: const TextStyle(fontSize: 12)),
                    backgroundColor: theme.cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.2)),
                    ),
                    onPressed: () => _sendQuickQuery(query),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
