import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_toggle_row.dart';

class NotificationsSection extends ConsumerWidget {
  const NotificationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final prefs = state.notificationPreferences;
    final notifier = ref.read(settingsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Delivery Methods',
          subtitle: 'How you receive notifications from Maya.',
          child: Column(
            children: [
              SettingsToggleRow(
                label: 'Push Notifications',
                subtitle: 'Receive alerts on your mobile device',
                icon: Icons.send_to_mobile_outlined,
                iconColor: const Color(0xFF3B82F6),
                value: prefs.pushNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(pushNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'In-App Notifications',
                subtitle: 'Show alerts in the top right bell icon',
                icon: Icons.notifications_active_outlined,
                iconColor: const Color(0xFFDB8750),
                value: prefs.inAppNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(inAppNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'Email Notifications',
                subtitle: 'Receive daily digests and urgent alerts via email',
                icon: Icons.email_outlined,
                iconColor: const Color(0xFF803B83),
                value: prefs.emailNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(emailNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'Notification Sounds',
                subtitle: 'Play a sound when a new notification arrives',
                icon: Icons.volume_up_outlined,
                iconColor: const Color(0xFF10B981),
                value: prefs.soundEnabled,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(soundEnabled: val)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Notification Types',
          subtitle: 'Choose what events trigger notifications.',
          child: Column(
            children: [
              SettingsToggleRow(
                label: 'Direct Messages',
                value: prefs.messageNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(messageNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'Announcements',
                value: prefs.announcementNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(announcementNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'Academic Reports',
                value: prefs.reportNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(reportNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'Schedule Changes',
                value: prefs.scheduleNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(scheduleNotifications: val)),
              ),
              const SettingsDivider(),
              SettingsToggleRow(
                label: 'Student Support Alerts',
                value: prefs.supportNotifications,
                onChanged: (val) => notifier.saveNotificationPreferences(
                    prefs.copyWith(supportNotifications: val)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
