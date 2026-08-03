import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/notifications/data/models/notification_model.dart';
import 'package:maya_flutter/portal/admin/home/notifications/data/repositories/notification_repository.dart';
import 'package:maya_flutter/portal/admin/home/notifications/services/push_notification_service.dart';

class NotificationState {
  final bool isLoading;
  final List<NotificationModel> notifications;
  final String? error;

  NotificationState({this.isLoading = false, this.notifications = const [], this.error});

  int get unreadCount => notifications.where((n) => n.unread).length;

  NotificationState copyWith({bool? isLoading, List<NotificationModel>? notifications, String? error}) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      error: error,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationRepository _repo;
  final PushNotificationService _pushService;

  NotificationNotifier(this._repo, this._pushService) : super(NotificationState()) {
    _init();
  }

  Future<void> _init() async {
    await _pushService.initialize();
    await _pushService.requestPermissions();
    await _pushService.registerDeviceToken();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getNotifications();
      state = state.copyWith(isLoading: false, notifications: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _repo.markAllAsRead();
      final updated = state.notifications.map((n) => NotificationModel(id: n.id, title: n.title, body: n.body, time: n.time, unread: false)).toList();
      state = state.copyWith(notifications: updated);
    } catch (e) {
      // Handle error
    }
  }

  Future<void> simulatePushNotification() async {
    await _pushService.showLocalNotification(
      title: 'New Maya Alert',
      body: 'This is a simulated push notification to verify foreground behavior.',
    );
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(
    ref.watch(notificationRepositoryProvider),
    ref.watch(pushNotificationServiceProvider),
  );
});
