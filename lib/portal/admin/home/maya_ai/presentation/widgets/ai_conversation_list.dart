import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_conversation_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_chat_provider.dart';

class AiConversationList extends ConsumerStatefulWidget {
  final VoidCallback? onConversationSelected;

  const AiConversationList({super.key, this.onConversationSelected});

  @override
  ConsumerState<AiConversationList> createState() => _AiConversationListState();
}

class _AiConversationListState extends ConsumerState<AiConversationList> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showRenameDialog(AiConversation conversation) {
    final controller = TextEditingController(text: conversation.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Conversation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter conversation title'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty) {
                ref.read(mayaAiChatProvider.notifier).renameConversation(conversation.id, newTitle);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(AiConversation conversation) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Conversation?'),
        content: Text('Are you sure you want to delete "${conversation.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              ref.read(mayaAiChatProvider.notifier).deleteConversation(conversation.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(mayaAiChatProvider);
    final theme = Theme.of(context);

    final filtered = chatState.conversations.where((c) {
      if (_searchQuery.isEmpty) return true;
      return c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (c.lastMessagePreview?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
    }).toList();

    return Container(
      width: double.infinity,
      color: theme.cardColor,
      child: Column(
        children: [
          // Header & New Chat button
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Conversations',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFFDB8750)),
                      tooltip: 'New Conversation',
                      onPressed: () {
                        ref.read(mayaAiChatProvider.notifier).createNewConversation();
                        widget.onConversationSelected?.call();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search conversations...',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // List
          Expanded(
            child: chatState.isLoadingConversations && chatState.conversations.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.chat_bubble_outline, size: 36, color: theme.disabledColor),
                              const SizedBox(height: 12),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? 'No matching conversations'
                                    : 'No conversations yet',
                                style: TextStyle(color: theme.disabledColor, fontSize: 13),
                              ),
                              if (_searchQuery.isEmpty) ...[
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('Start Chat', style: TextStyle(fontSize: 13)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDB8750),
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () {
                                    ref.read(mayaAiChatProvider.notifier).createNewConversation();
                                    widget.onConversationSelected?.call();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (ctx, index) {
                          final conv = filtered[index];
                          final isSelected = chatState.selectedConversation?.id == conv.id;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFDB8750).withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(color: const Color(0xFFDB8750).withValues(alpha: 0.3))
                                  : null,
                            ),
                            child: ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              leading: Icon(
                                Icons.chat_outlined,
                                size: 18,
                                color: isSelected ? const Color(0xFFDB8750) : Colors.grey,
                              ),
                              title: Text(
                                conv.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  fontSize: 13,
                                  color: isSelected
                                      ? const Color(0xFFDB8750)
                                      : theme.textTheme.bodyMedium?.color,
                                ),
                              ),
                              subtitle: Text(
                                conv.lastMessagePreview ?? DateFormat.MMMd().format(conv.updatedAt),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert, size: 16, color: Colors.grey),
                                padding: EdgeInsets.zero,
                                onSelected: (action) {
                                  if (action == 'rename') {
                                    _showRenameDialog(conv);
                                  } else if (action == 'delete') {
                                    _showDeleteDialog(conv);
                                  }
                                },
                                itemBuilder: (ctx) => [
                                  const PopupMenuItem(
                                    value: 'rename',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit_outlined, size: 16),
                                        SizedBox(width: 8),
                                        Text('Rename', style: TextStyle(fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Delete', style: TextStyle(fontSize: 13, color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                ref.read(mayaAiChatProvider.notifier).selectConversation(conv);
                                widget.onConversationSelected?.call();
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
