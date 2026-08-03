import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/admin/home/notifications/presentation/providers/notification_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notificationState = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        actions: [
          if (notificationState.unreadCount > 0)
            TextButton.icon(
              onPressed: () => ref.read(notificationProvider.notifier).markAllAsRead(),
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('Mark all read'),
              style: TextButton.styleFrom(
                foregroundColor: theme.primaryColor,
              ),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: _buildBody(context, notificationState, ref),
    );
  }

  Widget _buildBody(BuildContext context, NotificationState state, WidgetRef ref) {
    if (state.isLoading && state.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(state.error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(notificationProvider.notifier).fetchNotifications(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.withAlpha(150)),
            const SizedBox(height: 16),
            Text('No notifications', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('You\'re all caught up!', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(notificationProvider.notifier).fetchNotifications(),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: state.notifications.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final notification = state.notifications[index];
          final theme = Theme.of(context);
          
          return Container(
            color: notification.unread ? theme.primaryColor.withAlpha(15) : null,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: notification.unread ? theme.primaryColor.withAlpha(30) : theme.cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: notification.unread ? theme.primaryColor.withAlpha(50) : theme.dividerColor.withAlpha(50),
                  ),
                ),
                child: Icon(
                  notification.unread ? Icons.notifications_active : Icons.notifications_none,
                  color: notification.unread ? theme.primaryColor : Colors.grey,
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      notification.title,
                      style: TextStyle(
                        fontWeight: notification.unread ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    notification.time,
                    style: TextStyle(
                      fontSize: 12,
                      color: notification.unread ? theme.primaryColor : Colors.grey,
                      fontWeight: notification.unread ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  notification.body,
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color?.withAlpha(notification.unread ? 220 : 150),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
