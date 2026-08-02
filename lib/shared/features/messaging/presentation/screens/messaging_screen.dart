import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/messaging/presentation/providers/chat_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class MessagingScreen extends ConsumerWidget {
  const MessagingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatRoomsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_square), onPressed: () {}),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(
                  child: Text(state.error!,
                      style: const TextStyle(color: Colors.red)))
              : ListView.separated(
                  itemCount: state.rooms.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final room = state.rooms[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.1),
                        child: Icon(room.isGroup ? Icons.group : Icons.person,
                            color: Theme.of(context).primaryColor),
                      ),
                      title: Text(room.name,
                          style: TextStyle(
                              fontWeight: room.unreadCount > 0
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                      subtitle: Text(
                        room.lastMessage ?? 'No messages yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: room.unreadCount > 0
                                ? FontWeight.bold
                                : FontWeight.normal),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (room.lastMessageTime != null)
                            Text(room.lastMessageTime!,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 4),
                          if (room.unreadCount > 0)
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                  color: Theme.of(context)
                                          .extension<MayaColors>()
                                          ?.info ??
                                      AppTheme.primaryColor,
                                  shape: BoxShape.circle),
                              child: Text('${room.unreadCount}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      onTap: () => context.push('/messages/${room.id}'),
                    );
                  },
                ),
    );
  }
}
