import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/notifications/presentation/providers/notification_provider.dart';

class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationProvider);
    final unread = state.unreadCount;
    final theme = Theme.of(context);

    return IconButton(
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_outlined, size: 22),
          if (unread > 0)
            Positioned(
              right: -5,
              top: -5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDB8750),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.cardColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDB8750).withValues(alpha: 0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  unread > 99 ? '99+' : unread.toString(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      tooltip: 'View Notifications',
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const _NotificationListModal(),
        );
      },
    );
  }
}

class _NotificationListModal extends ConsumerWidget {
  const _NotificationListModal();

  // Helper to categorize notification visual styling
  ({IconData icon, Color color}) _getStyle(String title, String body) {
    final text = '${title.toLowerCase()} ${body.toLowerCase()}';
    if (text.contains('payment') ||
        text.contains('tuition') ||
        text.contains('fee') ||
        text.contains('\$')) {
      return (
        icon: Icons.payments_outlined,
        color: const Color(0xFFDB8750)
      ); // Maya Orange #DB8750
    } else if (text.contains('attendance') ||
        text.contains('absent') ||
        text.contains('flagged')) {
      return (icon: Icons.check_circle_outline_rounded, color: Colors.green);
    } else if (text.contains('grade') ||
        text.contains('result') ||
        text.contains('academic') ||
        text.contains('science')) {
      return (
        icon: Icons.workspace_premium_outlined,
        color: const Color(0xFF3B82F6)
      ); // Modern Blue
    } else if (text.contains('support') ||
        text.contains('iep') ||
        text.contains('counsellor')) {
      return (
        icon: Icons.support_agent_outlined,
        color: const Color(0xFF10B981)
      ); // Teal Green
    } else if (text.contains('announcement') ||
        text.contains('event') ||
        text.contains('concert')) {
      return (
        icon: Icons.campaign_outlined,
        color: const Color(0xFF803B83)
      ); // Maya Purple
    }
    return (
      icon: Icons.notifications_active_outlined,
      color: const Color(0xFFDB8750)
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationProvider);
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Top Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              // Header Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFDB8750).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.notifications_active_outlined,
                              color: Color(0xFFDB8750), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'System Notifications',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: theme.textTheme.titleLarge?.color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: state.unreadCount > 0
                                        ? const Color(0xFFDB8750)
                                            .withValues(alpha: 0.15)
                                        : theme.dividerColor
                                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    state.unreadCount > 0
                                        ? '${state.unreadCount} unread'
                                        : 'All caught up',
                                    style: TextStyle(
                                      color: state.unreadCount > 0
                                          ? const Color(0xFFDB8750)
                                          : theme.textTheme.bodySmall?.color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => ref
                              .read(notificationProvider.notifier)
                              .simulatePushNotification(),
                          icon: const Icon(Icons.send_outlined,
                              size: 14, color: Color(0xFFDB8750)),
                          label: const Text('Test Push',
                              style: TextStyle(
                                  color: Color(0xFFDB8750),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        if (state.unreadCount > 0) ...[
                          const SizedBox(width: 4),
                          TextButton.icon(
                            onPressed: () => ref
                                .read(notificationProvider.notifier)
                                .markAllAsRead(),
                            icon: const Icon(Icons.done_all_rounded,
                                size: 14, color: Colors.grey),
                            label: const Text('Mark all read',
                                style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Divider(
                  height: 1, color: theme.dividerColor.withValues(alpha: 0.12)),

              // Notification Cards List
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.notifications.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_off_outlined,
                                    size: 48,
                                    color: theme.dividerColor
                                        .withValues(alpha: 0.4)),
                                const SizedBox(height: 12),
                                Text('No notifications right now',
                                    style: TextStyle(
                                        color: theme.textTheme.bodyMedium?.color
                                            ?.withValues(alpha: 0.6))),
                              ],
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            itemCount: state.notifications.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final n = state.notifications[index];
                              final style = _getStyle(n.title, n.body);

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: n.unread
                                      ? style.color.withValues(alpha: 0.08)
                                      : theme.cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: n.unread
                                        ? style.color.withValues(alpha: 0.35)
                                        : theme.dividerColor
                                            .withValues(alpha: 0.12),
                                    width: n.unread ? 1.2 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Category Icon Box
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color:
                                            style.color.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(style.icon,
                                          color: style.color, size: 20),
                                    ),
                                    const SizedBox(width: 14),

                                    // Content Section
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  n.title,
                                                  style: TextStyle(
                                                    fontWeight: n.unread
                                                        ? FontWeight.bold
                                                        : FontWeight.w600,
                                                    fontSize: 14,
                                                    color: theme.textTheme
                                                        .titleMedium?.color,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Row(
                                                children: [
                                                  if (n.unread) ...[
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: style.color,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                  ],
                                                  Text(
                                                    n.time,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: n.unread
                                                          ? style.color
                                                          : theme.textTheme
                                                              .bodySmall?.color
                                                              ?.withValues(
                                                                  alpha: 0.6),
                                                      fontWeight: n.unread
                                                          ? FontWeight.w600
                                                          : FontWeight.normal,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            n.body,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: theme
                                                  .textTheme.bodyMedium?.color
                                                  ?.withValues(
                                                      alpha: n.unread
                                                          ? 0.9
                                                          : 0.65),
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
