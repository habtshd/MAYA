import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/notifications/data/models/notification_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_data.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

class NotificationRepository {
  NotificationRepository();

  Future<List<Map<String, dynamic>>> _getRawNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('notifications_data');
    if (raw == null) {
      await prefs.setString('notifications_data', jsonEncode(mockNotificationsList));
      raw = prefs.getString('notifications_data');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawNotifications(List<Map<String, dynamic>> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notifications_data', jsonEncode(notifications));
  }

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final data = await _getRawNotifications();
      return data.map((x) => NotificationModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final notifications = await _getRawNotifications();
      for (var notif in notifications) {
        notif['unread'] = false;
      }
      await _saveRawNotifications(notifications);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
