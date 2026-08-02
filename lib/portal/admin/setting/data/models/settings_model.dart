class UserPreferences {
  final String language;
  final String dateFormat;
  final String timeFormat;
  final String timezone;
  final bool compactSidebar;

  const UserPreferences({
    this.language = 'en',
    this.dateFormat = 'DD/MM/YYYY',
    this.timeFormat = '24h',
    this.timezone = 'UTC+3',
    this.compactSidebar = false,
  });

  UserPreferences copyWith({
    String? language,
    String? dateFormat,
    String? timeFormat,
    String? timezone,
    bool? compactSidebar,
  }) {
    return UserPreferences(
      language: language ?? this.language,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      timezone: timezone ?? this.timezone,
      compactSidebar: compactSidebar ?? this.compactSidebar,
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language,
        'dateFormat': dateFormat,
        'timeFormat': timeFormat,
        'timezone': timezone,
        'compactSidebar': compactSidebar,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        language: json['language'] as String? ?? 'en',
        dateFormat: json['dateFormat'] as String? ?? 'DD/MM/YYYY',
        timeFormat: json['timeFormat'] as String? ?? '24h',
        timezone: json['timezone'] as String? ?? 'UTC+3',
        compactSidebar: json['compactSidebar'] as bool? ?? false,
      );
}

class NotificationPreferences {
  final bool pushNotifications;
  final bool inAppNotifications;
  final bool emailNotifications;
  final bool messageNotifications;
  final bool announcementNotifications;
  final bool reportNotifications;
  final bool scheduleNotifications;
  final bool supportNotifications;
  final bool soundEnabled;

  const NotificationPreferences({
    this.pushNotifications = true,
    this.inAppNotifications = true,
    this.emailNotifications = true,
    this.messageNotifications = true,
    this.announcementNotifications = true,
    this.reportNotifications = true,
    this.scheduleNotifications = true,
    this.supportNotifications = true,
    this.soundEnabled = true,
  });

  NotificationPreferences copyWith({
    bool? pushNotifications,
    bool? inAppNotifications,
    bool? emailNotifications,
    bool? messageNotifications,
    bool? announcementNotifications,
    bool? reportNotifications,
    bool? scheduleNotifications,
    bool? supportNotifications,
    bool? soundEnabled,
  }) {
    return NotificationPreferences(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      inAppNotifications: inAppNotifications ?? this.inAppNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      messageNotifications: messageNotifications ?? this.messageNotifications,
      announcementNotifications:
          announcementNotifications ?? this.announcementNotifications,
      reportNotifications: reportNotifications ?? this.reportNotifications,
      scheduleNotifications:
          scheduleNotifications ?? this.scheduleNotifications,
      supportNotifications: supportNotifications ?? this.supportNotifications,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'pushNotifications': pushNotifications,
        'inAppNotifications': inAppNotifications,
        'emailNotifications': emailNotifications,
        'messageNotifications': messageNotifications,
        'announcementNotifications': announcementNotifications,
        'reportNotifications': reportNotifications,
        'scheduleNotifications': scheduleNotifications,
        'supportNotifications': supportNotifications,
        'soundEnabled': soundEnabled,
      };

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      NotificationPreferences(
        pushNotifications: json['pushNotifications'] as bool? ?? true,
        inAppNotifications: json['inAppNotifications'] as bool? ?? true,
        emailNotifications: json['emailNotifications'] as bool? ?? true,
        messageNotifications: json['messageNotifications'] as bool? ?? true,
        announcementNotifications:
            json['announcementNotifications'] as bool? ?? true,
        reportNotifications: json['reportNotifications'] as bool? ?? true,
        scheduleNotifications: json['scheduleNotifications'] as bool? ?? true,
        supportNotifications: json['supportNotifications'] as bool? ?? true,
        soundEnabled: json['soundEnabled'] as bool? ?? true,
      );
}

class OrganizationSettings {
  final String schoolName;
  final String contactEmail;
  final String contactPhone;
  final String address;
  final String currentAcademicYear;
  final String currentTerm;
  final List<String> workingDays;
  final String timezone;

  const OrganizationSettings({
    this.schoolName = 'Maya International School',
    this.contactEmail = 'info@mayaschool.edu',
    this.contactPhone = '+1 (555) 000-0000',
    this.address = '123 Education Lane, Knowledge City',
    this.currentAcademicYear = '2025/26',
    this.currentTerm = 'Term 2',
    this.workingDays = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday'
    ],
    this.timezone = 'UTC+3',
  });

  OrganizationSettings copyWith({
    String? schoolName,
    String? contactEmail,
    String? contactPhone,
    String? address,
    String? currentAcademicYear,
    String? currentTerm,
    List<String>? workingDays,
    String? timezone,
  }) {
    return OrganizationSettings(
      schoolName: schoolName ?? this.schoolName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      address: address ?? this.address,
      currentAcademicYear: currentAcademicYear ?? this.currentAcademicYear,
      currentTerm: currentTerm ?? this.currentTerm,
      workingDays: workingDays ?? this.workingDays,
      timezone: timezone ?? this.timezone,
    );
  }
}

class IntegrationStatus {
  final String id;
  final String name;
  final String description;
  final String category;
  final bool isConnected;
  final String? connectedAs;
  final String? lastSync;

  const IntegrationStatus({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.isConnected = false,
    this.connectedAs,
    this.lastSync,
  });

  IntegrationStatus copyWith({bool? isConnected, String? connectedAs, String? lastSync}) {
    return IntegrationStatus(
      id: id,
      name: name,
      description: description,
      category: category,
      isConnected: isConnected ?? this.isConnected,
      connectedAs: connectedAs ?? this.connectedAs,
      lastSync: lastSync ?? this.lastSync,
    );
  }
}

class ManagedUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final String lastLogin;

  const ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.lastLogin,
  });

  ManagedUser copyWith({String? role, bool? isActive}) {
    return ManagedUser(
      id: id,
      name: name,
      email: email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      lastLogin: lastLogin,
    );
  }
}

class AuditLogEntry {
  final String id;
  final String actor;
  final String action;
  final String target;
  final String time;
  final String severity;

  const AuditLogEntry({
    required this.id,
    required this.actor,
    required this.action,
    required this.target,
    required this.time,
    required this.severity,
  });
}
