import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/providers/communications_provider.dart';

class ConversationListPanel extends ConsumerWidget {
  const ConversationListPanel({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final conversationsAsync = ref.watch(conversationsStreamProvider);
    final state = ref.watch(communicationsProvider);
    final notifier = ref.read(communicationsProvider.notifier);

    return Container(
      width: isMobile ? double.infinity : 350,
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: isMobile ? null : Border(right: BorderSide(color: theme.dividerColor.withAlpha(25))),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Messages', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.edit_square, color: AppTheme.primaryColor),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor.withAlpha(25)),
                  ),
                  child: TextField(
                    decoration: const InputDecoration(
                      icon: Icon(Icons.search, color: Colors.grey, size: 20),
                      hintText: 'Search messages...',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: notifier.setSearchQuery,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: conversationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
              data: (conversations) {
                if (conversations.isEmpty) {
                  return const Center(child: Text('No conversations found.', style: TextStyle(color: Colors.grey)));
                }
                return ListView.builder(
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final convo = conversations[index];
                    final isSelected = state.selectedConversationId == convo.id && !isMobile;
                    
                    return InkWell(
                      onTap: () {
                        notifier.selectConversation(convo.id);
                        if (isMobile) {
                          context.push('/communications/${convo.id}');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        color: isSelected ? AppTheme.primaryColor.withAlpha(20) : null,
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: _getAvatarColor(convo.type),
                                  child: Text(convo.name.substring(0, 1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                                if (convo.isOnline)
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: theme.cardColor, width: 2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          convo.name,
                                          style: TextStyle(fontWeight: convo.unreadCount > 0 ? FontWeight.bold : FontWeight.w600, fontSize: 15),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        _formatTime(convo.lastMessageTime),
                                        style: TextStyle(fontSize: 12, color: convo.unreadCount > 0 ? AppTheme.primaryColor : Colors.grey, fontWeight: convo.unreadCount > 0 ? FontWeight.bold : FontWeight.normal),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          convo.lastMessageText,
                                          style: TextStyle(fontSize: 13, color: convo.unreadCount > 0 ? theme.textTheme.bodyMedium?.color : Colors.grey),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (convo.unreadCount > 0)
                                        Container(
                                          margin: const EdgeInsets.only(left: 8),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: const BoxDecoration(color: AppTheme.primaryColor, shape: BoxShape.circle),
                                          child: Text(convo.unreadCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                      if (convo.isPinned)
                                        const Padding(
                                          padding: EdgeInsets.only(left: 8),
                                          child: Icon(Icons.push_pin, size: 14, color: Colors.grey),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getAvatarColor(String type) {
    switch (type) {
      case 'Group': return Colors.purple;
      case 'Announcement': return Colors.orange;
      default: return Colors.blue;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.year == now.year && time.month == now.month && time.day == now.day) {
      return DateFormat('h:mm a').format(time);
    }
    return DateFormat('MMM d').format(time);
  }
}
