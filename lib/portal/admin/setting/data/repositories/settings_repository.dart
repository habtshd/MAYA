import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/admin/setting/data/models/settings_model.dart';

class SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepository(this._prefs);

  // ─── User Preferences ────────────────────────────────────────────────────
  UserPreferences loadUserPreferences() {
    final raw = _prefs.getString('user_preferences');
    if (raw == null) return const UserPreferences();
    try {
      return UserPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const UserPreferences();
    }
  }

  Future<void> saveUserPreferences(UserPreferences prefs) async {
    await _prefs.setString('user_preferences', jsonEncode(prefs.toJson()));
  }

  // ─── Notification Preferences ────────────────────────────────────────────
  NotificationPreferences loadNotificationPreferences() {
    final raw = _prefs.getString('notification_preferences');
    if (raw == null) return const NotificationPreferences();
    try {
      return NotificationPreferences.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const NotificationPreferences();
    }
  }

  Future<void> saveNotificationPreferences(
      NotificationPreferences prefs) async {
    await _prefs.setString(
        'notification_preferences', jsonEncode(prefs.toJson()));
  }

  // ─── Theme ───────────────────────────────────────────────────────────────
  String loadThemeMode() => _prefs.getString('theme_mode') ?? 'system';

  Future<void> saveThemeMode(String mode) async {
    await _prefs.setString('theme_mode', mode);
  }

  // ─── Organization Settings ────────────────────────────────────────────────
  OrganizationSettings loadOrganizationSettings() {
    final raw = _prefs.getString('organization_settings');
    if (raw == null) return const OrganizationSettings();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return OrganizationSettings(
        schoolName:
            json['schoolName'] as String? ?? 'Maya International School',
        contactEmail: json['contactEmail'] as String? ?? 'info@mayaschool.edu',
        contactPhone: json['contactPhone'] as String? ?? '+1 (555) 000-0000',
        address:
            json['address'] as String? ?? '123 Education Lane, Knowledge City',
        currentAcademicYear:
            json['currentAcademicYear'] as String? ?? '2025/26',
        currentTerm: json['currentTerm'] as String? ?? 'Term 2',
        workingDays: (json['workingDays'] as List<dynamic>?)?.cast<String>() ??
            const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
        timezone: json['timezone'] as String? ?? 'UTC+3',
      );
    } catch (_) {
      return const OrganizationSettings();
    }
  }

  Future<void> saveOrganizationSettings(OrganizationSettings settings) async {
    await _prefs.setString(
        'organization_settings',
        jsonEncode({
          'schoolName': settings.schoolName,
          'contactEmail': settings.contactEmail,
          'contactPhone': settings.contactPhone,
          'address': settings.address,
          'currentAcademicYear': settings.currentAcademicYear,
          'currentTerm': settings.currentTerm,
          'workingDays': settings.workingDays,
          'timezone': settings.timezone,
        }));
  }

  // ─── Managed Users ────────────────────────────────────────────────────────
  List<ManagedUser> getManagedUsers() {
    final raw = _prefs.getString('managed_users');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => ManagedUser(
                  id: e['id'] as String? ?? '',
                  name: e['name'] as String? ?? '',
                  email: e['email'] as String? ?? '',
                  role: e['role'] as String? ?? '',
                  isActive: e['isActive'] as bool? ?? true,
                  lastLogin: e['lastLogin'] as String? ?? '',
                ))
            .toList();
      } catch (_) {}
    }
    // Initial default seed
    return const [
      ManagedUser(
          id: 'U-1',
          name: 'Admin User',
          email: 'admin@maya.app',
          role: 'admin',
          isActive: true,
          lastLogin: 'Today, 09:12 AM'),
      ManagedUser(
          id: 'U-2',
          name: 'Daniel Rivera',
          email: 'daniel.r@maya.app',
          role: 'teacher',
          isActive: true,
          lastLogin: 'Today, 08:45 AM'),
      ManagedUser(
          id: 'U-3',
          name: 'Ms. Chen',
          email: 'ms.chen@maya.app',
          role: 'teacher',
          isActive: true,
          lastLogin: 'Yesterday'),
      ManagedUser(
          id: 'U-4',
          name: 'Parent Portal User',
          email: 'parent@maya.app',
          role: 'parent',
          isActive: true,
          lastLogin: '3 days ago'),
      ManagedUser(
          id: 'U-5',
          name: 'Inactive Staff',
          email: 'inactive@maya.app',
          role: 'teacher',
          isActive: false,
          lastLogin: '2 months ago'),
    ];
  }

  Future<void> saveManagedUsers(List<ManagedUser> users) async {
    await _prefs.setString(
        'managed_users',
        jsonEncode(users
            .map((u) => {
                  'id': u.id,
                  'name': u.name,
                  'email': u.email,
                  'role': u.role,
                  'isActive': u.isActive,
                  'lastLogin': u.lastLogin,
                })
            .toList()));
  }

  // ─── Integrations ─────────────────────────────────────────────────────────
  List<IntegrationStatus> loadIntegrations() {
    final raw = _prefs.getString('integrations');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((e) {
          final m = e as Map<String, dynamic>;
          return IntegrationStatus(
            id: m['id'] as String,
            name: m['name'] as String,
            description: m['description'] as String,
            category: m['category'] as String,
            isConnected: m['isConnected'] as bool? ?? false,
            connectedAs: m['connectedAs'] as String?,
            lastSync: m['lastSync'] as String?,
          );
        }).toList();
      } catch (_) {}
    }
    return const [
      IntegrationStatus(
          id: 'int-notifications',
          name: 'Push Notifications',
          description: 'Send push notifications to mobile devices via FCM.',
          category: 'Communication',
          isConnected: true,
          connectedAs: 'Maya School Project',
          lastSync: 'Today, 09:00 AM'),
      IntegrationStatus(
          id: 'int-payments',
          name: 'Payment Gateway',
          description: 'Process tuition and fee payments securely.',
          category: 'Finance',
          isConnected: false),
      IntegrationStatus(
          id: 'int-ai',
          name: 'MayaAI Engine',
          description:
              'AI-powered school analytics and diagnostic intelligence.',
          category: 'AI & Analytics',
          isConnected: true,
          connectedAs: 'Enterprise License',
          lastSync: 'Continuous'),
      IntegrationStatus(
          id: 'int-email',
          name: 'Email Service',
          description:
              'Send transactional and bulk emails to parents and staff.',
          category: 'Communication',
          isConnected: false),
      IntegrationStatus(
          id: 'int-storage',
          name: 'Cloud Storage',
          description: 'Store documents, media, and backups in the cloud.',
          category: 'Storage',
          isConnected: true,
          connectedAs: 'Maya-Cloud-Bucket-001',
          lastSync: 'Today, 07:30 AM'),
      IntegrationStatus(
          id: 'int-sms',
          name: 'SMS Gateway',
          description: 'Send SMS reminders and alerts to parents.',
          category: 'Communication',
          isConnected: false),
    ];
  }

  Future<void> saveIntegrations(List<IntegrationStatus> integrations) async {
    await _prefs.setString(
        'integrations',
        jsonEncode(integrations
            .map((i) => {
                  'id': i.id,
                  'name': i.name,
                  'description': i.description,
                  'category': i.category,
                  'isConnected': i.isConnected,
                  'connectedAs': i.connectedAs,
                  'lastSync': i.lastSync,
                })
            .toList()));
  }

  // ─── Audit Logs ────────────────────────────────────────────────────────────
  List<AuditLogEntry> getAuditLogs() {
    final raw = _prefs.getString('audit_logs');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => AuditLogEntry(
                  id: e['id'] as String? ?? '',
                  actor: e['actor'] as String? ?? '',
                  action: e['action'] as String? ?? '',
                  target: e['target'] as String? ?? '',
                  time: e['time'] as String? ?? '',
                  severity: e['severity'] as String? ?? '',
                ))
            .toList();
      } catch (_) {}
    }
    // Initial default seed
    return const [
      AuditLogEntry(
          id: 'al1',
          actor: 'Admin User',
          action: 'Updated organization settings',
          target: 'School Name',
          time: 'Today, 09:12 AM',
          severity: 'info'),
      AuditLogEntry(
          id: 'al2',
          actor: 'Admin User',
          action: 'Deactivated user account',
          target: 'inactive@maya.app',
          time: 'Yesterday, 02:30 PM',
          severity: 'warning'),
      AuditLogEntry(
          id: 'al3',
          actor: 'Daniel Rivera',
          action: 'Changed password',
          target: 'Own account',
          time: 'Yesterday, 11:15 AM',
          severity: 'info'),
      AuditLogEntry(
          id: 'al4',
          actor: 'System',
          action: 'Automatic backup completed',
          target: 'Full database snapshot',
          time: '2 days ago, 03:00 AM',
          severity: 'success'),
      AuditLogEntry(
          id: 'al5',
          actor: 'Admin User',
          action: 'Connected integration',
          target: 'Push Notifications (FCM)',
          time: '3 days ago, 10:05 AM',
          severity: 'info'),
      AuditLogEntry(
          id: 'al6',
          actor: 'Admin User',
          action: 'Exported student data',
          target: 'Students CSV (200 records)',
          time: '5 days ago, 14:20 PM',
          severity: 'warning'),
    ];
  }

  Future<void> saveAuditLogs(List<AuditLogEntry> logs) async {
    await _prefs.setString(
        'audit_logs',
        jsonEncode(logs
            .map((l) => {
                  'id': l.id,
                  'actor': l.actor,
                  'action': l.action,
                  'target': l.target,
                  'time': l.time,
                  'severity': l.severity,
                })
            .toList()));
  }

  // ─── Active Sessions ───────────────────────────────────────────────────────
  List<Map<String, String>> getActiveSessions() {
    final raw = _prefs.getString('active_sessions');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((e) => Map<String, String>.from(e as Map)).toList();
      } catch (_) {}
    }
    // Initial default seed
    return [
      {
        'device': 'Chrome — Windows',
        'location': 'Dubai, UAE',
        'ip': '192.168.1.1',
        'lastActive': 'Now (current session)',
        'isCurrent': 'true'
      },
      {
        'device': 'Safari — iPhone 15',
        'location': 'Dubai, UAE',
        'ip': '192.168.1.55',
        'lastActive': '2 hours ago',
        'isCurrent': 'false'
      },
      {
        'device': 'Chrome — MacBook Pro',
        'location': 'Abu Dhabi, UAE',
        'ip': '10.0.0.12',
        'lastActive': 'Yesterday',
        'isCurrent': 'false'
      },
    ];
  }

  Future<void> saveActiveSessions(List<Map<String, String>> sessions) async {
    await _prefs.setString('active_sessions', jsonEncode(sessions));
  }
}
