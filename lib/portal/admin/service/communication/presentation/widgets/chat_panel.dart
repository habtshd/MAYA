import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/providers/communications_provider.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/widgets/message_composer.dart';

class ChatPanel extends ConsumerWidget {
  const ChatPanel({super.key, this.isMobile = false});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(communicationsProvider);
    final messagesAsync = ref.watch(currentMessagesStreamProvider);
    final conversationsAsync = ref.watch(conversationsStreamProvider);

    if (state.selectedConversationId == null || state.selectedConversationId!.isEmpty) {
      return Container(
        color: theme.scaffoldBackgroundColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.forum_outlined, size: 64, color: Colors.grey.withAlpha(100)),
              const SizedBox(height: 16),
              Text('Select a conversation to start messaging', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    final conversation = conversationsAsync.valueOrNull?.firstWhere((c) => c.id == state.selectedConversationId);
    if (conversation == null) return const SizedBox();

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          // Chat Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(bottom: BorderSide(color: theme.dividerColor.withAlpha(25))),
            ),
            child: Row(
              children: [
                if (isMobile) ...[
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      ref.read(communicationsProvider.notifier).clearSelection();
                      context.pop();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.blue,
                  child: Text(conversation.name.substring(0, 1), style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(conversation.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(conversation.isOnline ? 'Online' : conversation.type, style: TextStyle(fontSize: 12, color: conversation.isOnline ? Colors.green : Colors.grey)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.call_outlined), onPressed: () {}),
                IconButton(icon: const Icon(Icons.videocam_outlined), onPressed: () {}),
                if (!isMobile) IconButton(icon: const Icon(Icons.info_outline), onPressed: () {}),
              ],
            ),
          ),
          // Messages List
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('No messages yet.'));
                }
                // Reverse the list so the newest messages are at the bottom using reverse: true on ListView
                final reversedMessages = List.from(messages.reversed);
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  reverse: true,
                  itemCount: reversedMessages.length,
                  itemBuilder: (context, index) {
                    final msg = reversedMessages[index];
                    return _buildMessageBubble(msg, theme);
                  },
                );
              },
            ),
          ),
          // Message Composer
          const MessageComposer(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(message, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isMe) ...[
            const CircleAvatar(radius: 14, backgroundColor: Colors.grey, child: Icon(Icons.person, size: 16, color: Colors.white)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isMe ? AppTheme.primaryColor : theme.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isMe ? 16 : 4),
                  bottomRight: Radius.circular(message.isMe ? 4 : 16),
                ),
                border: message.isMe ? null : Border.all(color: theme.dividerColor.withAlpha(25)),
              ),
              child: Column(
                crossAxisAlignment: message.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(color: message.isMe ? Colors.white : theme.textTheme.bodyMedium?.color),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('h:mm a').format(message.timestamp),
                        style: TextStyle(fontSize: 10, color: message.isMe ? Colors.white70 : Colors.grey),
                      ),
                      if (message.isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.status == 'Read' ? Icons.done_all : Icons.check,
                          size: 12,
                          color: message.status == 'Read' ? Colors.blue[200] : Colors.white70,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
