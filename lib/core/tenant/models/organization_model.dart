import 'package:flutter/material.dart';

class FeatureConfig {
  final bool students;
  final bool parents;
  final bool teachers;
  final bool classes;
  final bool subjects;
  final bool attendance;
  final bool assignments;
  final bool exams;
  final bool grades;
  final bool timetable;
  final bool fees;
  final bool payments;
  final bool finance;
  final bool announcements;
  final bool events;
  final bool messaging;
  final bool notifications;
  final bool library;
  final bool transportation;
  final bool reports;
  final bool documents;
  final bool staff;
  final bool elearning;
  final bool hostel;
  final bool canteen;
  final bool laboratories;
  final bool discipline;
  final bool support;
  final bool visitors;
  final bool alumni;
  final bool aiAssistant;

  const FeatureConfig({
    this.students = true,
    this.parents = true,
    this.teachers = true,
    this.classes = true,
    this.subjects = true,
    this.attendance = true,
    this.assignments = true,
    this.exams = true,
    this.grades = true,
    this.timetable = true,
    this.fees = true,
    this.payments = true,
    this.finance = true,
    this.announcements = true,
    this.events = true,
    this.messaging = true,
    this.notifications = true,
    this.library = true,
    this.transportation = true,
    this.reports = true,
    this.documents = true,
    this.staff = true,
    this.elearning = true,
    this.hostel = true,
    this.canteen = true,
    this.laboratories = true,
    this.discipline = true,
    this.support = true,
    this.visitors = true,
    this.alumni = true,
    this.aiAssistant = true,
  });

  bool isEnabled(String moduleKey) {
    switch (moduleKey.toLowerCase()) {
      case 'students':
      case 'student':
        return students == true;
      case 'parents':
      case 'parent':
        return parents == true;
      case 'teachers':
      case 'teacher':
        return teachers == true;
      case 'classes':
      case 'academics':
        return classes == true;
      case 'subjects':
        return subjects == true;
      case 'attendance':
        return attendance == true;
      case 'assignments':
        return assignments == true;
      case 'exams':
        return exams == true;
      case 'grades':
        return grades == true;
      case 'timetable':
        return timetable == true;
      case 'fees':
        return fees == true;
      case 'payments':
      case 'payment':
        return payments == true;
      case 'finance':
      case 'salaries':
      case 'payroll':
        return finance == true;
      case 'announcements':
      case 'announcement':
        return announcements == true;
      case 'events':
      case 'calendar':
        return events == true;
      case 'messaging':
      case 'messages':
      case 'chat':
        return messaging == true;
      case 'notifications':
      case 'notification':
        return notifications == true;
      case 'library':
        return library == true;
      case 'transportation':
      case 'transport':
      case 'driver':
        return transportation == true;
      case 'reports':
      case 'report':
        return reports == true;
      case 'documents':
      case 'document':
        return documents == true;
      case 'staff':
      case 'employees':
        return staff == true;
      case 'elearning':
      case 'courses':
        return elearning == true;
      case 'hostel':
      case 'hostels':
        return hostel == true;
      case 'canteen':
        return canteen == true;
      case 'laboratories':
      case 'labs':
        return laboratories == true;
      case 'discipline':
        return discipline == true;
      case 'support':
        return support == true;
      case 'visitors':
      case 'visitor':
        return visitors == true;
      case 'alumni':
        return alumni == true;
      case 'aiassistant':
      case 'maya-ai':
      case 'mayaai':
      case 'ai':
        return aiAssistant == true;
      default:
        return true;
    }
  }

  FeatureConfig copyWith({
    bool? students,
    bool? parents,
    bool? teachers,
    bool? classes,
    bool? subjects,
    bool? attendance,
    bool? assignments,
    bool? exams,
    bool? grades,
    bool? timetable,
    bool? fees,
    bool? payments,
    bool? finance,
    bool? announcements,
    bool? events,
    bool? messaging,
    bool? notifications,
    bool? library,
    bool? transportation,
    bool? reports,
    bool? documents,
    bool? staff,
    bool? elearning,
    bool? hostel,
    bool? canteen,
    bool? laboratories,
    bool? discipline,
    bool? support,
    bool? visitors,
    bool? alumni,
    bool? aiAssistant,
  }) {
    return FeatureConfig(
      students: students ?? this.students,
      parents: parents ?? this.parents,
      teachers: teachers ?? this.teachers,
      classes: classes ?? this.classes,
      subjects: subjects ?? this.subjects,
      attendance: attendance ?? this.attendance,
      assignments: assignments ?? this.assignments,
      exams: exams ?? this.exams,
      grades: grades ?? this.grades,
      timetable: timetable ?? this.timetable,
      fees: fees ?? this.fees,
      payments: payments ?? this.payments,
      finance: finance ?? this.finance,
      announcements: announcements ?? this.announcements,
      events: events ?? this.events,
      messaging: messaging ?? this.messaging,
      notifications: notifications ?? this.notifications,
      library: library ?? this.library,
      transportation: transportation ?? this.transportation,
      reports: reports ?? this.reports,
      documents: documents ?? this.documents,
      staff: staff ?? this.staff,
      elearning: elearning ?? this.elearning,
      hostel: hostel ?? this.hostel,
      canteen: canteen ?? this.canteen,
      laboratories: laboratories ?? this.laboratories,
      discipline: discipline ?? this.discipline,
      support: support ?? this.support,
      visitors: visitors ?? this.visitors,
      alumni: alumni ?? this.alumni,
      aiAssistant: aiAssistant ?? this.aiAssistant,
    );
  }

  Map<String, dynamic> toJson() => {
        'students': students,
        'parents': parents,
        'teachers': teachers,
        'classes': classes,
        'subjects': subjects,
        'attendance': attendance,
        'assignments': assignments,
        'exams': exams,
        'grades': grades,
        'timetable': timetable,
        'fees': fees,
        'payments': payments,
        'finance': finance,
        'announcements': announcements,
        'events': events,
        'messaging': messaging,
        'notifications': notifications,
        'library': library,
        'transportation': transportation,
        'reports': reports,
        'documents': documents,
        'staff': staff,
        'elearning': elearning,
        'hostel': hostel,
        'canteen': canteen,
        'laboratories': laboratories,
        'discipline': discipline,
        'support': support,
        'visitors': visitors,
        'alumni': alumni,
        'aiAssistant': aiAssistant,
      };

  factory FeatureConfig.fromJson(Map<String, dynamic> json) => FeatureConfig(
        students: json['students'] == true || (json['students'] == null),
        parents: json['parents'] == true || (json['parents'] == null),
        teachers: json['teachers'] == true || (json['teachers'] == null),
        classes: json['classes'] == true || (json['classes'] == null),
        subjects: json['subjects'] == true || (json['subjects'] == null),
        attendance: json['attendance'] == true || (json['attendance'] == null),
        assignments: json['assignments'] == true || (json['assignments'] == null),
        exams: json['exams'] == true || (json['exams'] == null),
        grades: json['grades'] == true || (json['grades'] == null),
        timetable: json['timetable'] == true || (json['timetable'] == null),
        fees: json['fees'] == true || (json['fees'] == null),
        payments: json['payments'] == true || (json['payments'] == null),
        finance: json['finance'] == true || (json['finance'] == null),
        announcements: json['announcements'] == true || (json['announcements'] == null),
        events: json['events'] == true || (json['events'] == null),
        messaging: json['messaging'] == true || (json['messaging'] == null),
        notifications: json['notifications'] == true || (json['notifications'] == null),
        library: json['library'] == true || (json['library'] == null),
        transportation: json['transportation'] == true || (json['transportation'] == null),
        reports: json['reports'] == true || (json['reports'] == null),
        documents: json['documents'] == true || (json['documents'] == null),
        staff: json['staff'] == true || (json['staff'] == null),
        elearning: json['elearning'] == true || (json['elearning'] == null),
        hostel: json['hostel'] == true || (json['hostel'] == null),
        canteen: json['canteen'] == true || (json['canteen'] == null),
        laboratories: json['laboratories'] == true || (json['laboratories'] == null),
        discipline: json['discipline'] == true || (json['discipline'] == null),
        support: json['support'] == true || (json['support'] == null),
        visitors: json['visitors'] == true || (json['visitors'] == null),
        alumni: json['alumni'] == true || (json['alumni'] == null),
        aiAssistant: json['aiAssistant'] == true || (json['aiAssistant'] == null),
      );
}

class BrandingConfig {
  final String logo;
  final String aiLogo;
  final String favicon;
  final String primaryColorHex;
  final String secondaryColorHex;
  final String accentColorHex;
  final String buttonColorHex;
  final String buttonTextColorHex;
  final String textColorHex;
  final String iconColorHex;
  final String fontFamily;
  final String loginBackgroundUrl;
  final String dashboardBanner;
  final String emailHeader;
  final String notificationIcon;
  final String sidebarStyle; // 'sage', 'brand_tinted', 'dark_contrast', 'pure_white'
  final String headerStyle; // 'minimal', 'card', 'brand_accent'
  final String sidebarBackgroundColor;
  final String headerBackgroundColor;
  final bool showAcademicYearFooter;
  final bool showAiButtonInHeader;

  const BrandingConfig({
    this.logo = 'assets/images/logo.png',
    this.aiLogo = '',
    this.favicon = 'assets/images/logo.png',
    this.primaryColorHex = '#CD7F32', // Maya bronze
    this.secondaryColorHex = '#1B4332', // Maya deep sage/pine
    this.accentColorHex = '#E58D52', // Warm amber accent
    this.buttonColorHex = '',
    this.buttonTextColorHex = '',
    this.textColorHex = '',
    this.iconColorHex = '',
    this.fontFamily = 'Inter',
    this.loginBackgroundUrl = '',
    this.dashboardBanner = '',
    this.emailHeader = '',
    this.notificationIcon = '',
    this.sidebarStyle = 'sage',
    this.headerStyle = 'minimal',
    this.sidebarBackgroundColor = '',
    this.headerBackgroundColor = '',
    this.showAcademicYearFooter = true,
    this.showAiButtonInHeader = true,
  });

  Color get primaryColor => _parseColor(primaryColorHex, const Color(0xFFCD7F32));
  Color get secondaryColor => _parseColor(secondaryColorHex, const Color(0xFF1B4332));
  Color get accentColor => _parseColor(accentColorHex, const Color(0xFFE58D52));

  Color get buttonColor => buttonColorHex.isNotEmpty
      ? _parseColor(buttonColorHex, primaryColor)
      : primaryColor;

  Color get buttonTextColor => buttonTextColorHex.isNotEmpty
      ? _parseColor(buttonTextColorHex, Colors.white)
      : Colors.white;

  Color get textColor => textColorHex.isNotEmpty
      ? _parseColor(textColorHex, const Color(0xFF0F172A))
      : const Color(0xFF0F172A);

  Color get iconColor => iconColorHex.isNotEmpty
      ? _parseColor(iconColorHex, primaryColor)
      : primaryColor;

  Color get headerColor => headerBackgroundColor.isNotEmpty
      ? _parseColor(headerBackgroundColor, Colors.white)
      : Colors.white;

  Color get sidebarColor => sidebarBackgroundColor.isNotEmpty
      ? _parseColor(sidebarBackgroundColor, const Color(0xFFE4F0EE))
      : const Color(0xFFE4F0EE);

  String get effectiveAiLogo => aiLogo.trim().isNotEmpty ? aiLogo.trim() : logo;

  static Color _parseColor(String hex, Color fallback) {
    try {
      final buffer = StringBuffer();
      String clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) buffer.write('ff');
      buffer.write(clean);
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  BrandingConfig copyWith({
    String? logo,
    String? aiLogo,
    String? favicon,
    String? primaryColorHex,
    String? secondaryColorHex,
    String? accentColorHex,
    String? buttonColorHex,
    String? buttonTextColorHex,
    String? textColorHex,
    String? iconColorHex,
    String? fontFamily,
    String? loginBackgroundUrl,
    String? dashboardBanner,
    String? emailHeader,
    String? notificationIcon,
    String? sidebarStyle,
    String? headerStyle,
    String? sidebarBackgroundColor,
    String? headerBackgroundColor,
    bool? showAcademicYearFooter,
    bool? showAiButtonInHeader,
  }) {
    return BrandingConfig(
      logo: logo ?? this.logo,
      aiLogo: aiLogo ?? this.aiLogo,
      favicon: favicon ?? this.favicon,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      secondaryColorHex: secondaryColorHex ?? this.secondaryColorHex,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      buttonColorHex: buttonColorHex ?? this.buttonColorHex,
      buttonTextColorHex: buttonTextColorHex ?? this.buttonTextColorHex,
      textColorHex: textColorHex ?? this.textColorHex,
      iconColorHex: iconColorHex ?? this.iconColorHex,
      fontFamily: fontFamily ?? this.fontFamily,
      loginBackgroundUrl: loginBackgroundUrl ?? this.loginBackgroundUrl,
      dashboardBanner: dashboardBanner ?? this.dashboardBanner,
      emailHeader: emailHeader ?? this.emailHeader,
      notificationIcon: notificationIcon ?? this.notificationIcon,
      sidebarStyle: sidebarStyle ?? this.sidebarStyle,
      headerStyle: headerStyle ?? this.headerStyle,
      sidebarBackgroundColor: sidebarBackgroundColor ?? this.sidebarBackgroundColor,
      headerBackgroundColor: headerBackgroundColor ?? this.headerBackgroundColor,
      showAcademicYearFooter: showAcademicYearFooter ?? this.showAcademicYearFooter,
      showAiButtonInHeader: showAiButtonInHeader ?? this.showAiButtonInHeader,
    );
  }

  Map<String, dynamic> toJson() => {
        'logo': logo,
        'aiLogo': aiLogo,
        'favicon': favicon,
        'primaryColorHex': primaryColorHex,
        'secondaryColorHex': secondaryColorHex,
        'accentColorHex': accentColorHex,
        'buttonColorHex': buttonColorHex,
        'buttonTextColorHex': buttonTextColorHex,
        'textColorHex': textColorHex,
        'iconColorHex': iconColorHex,
        'fontFamily': fontFamily,
        'loginBackgroundUrl': loginBackgroundUrl,
        'dashboardBanner': dashboardBanner,
        'emailHeader': emailHeader,
        'notificationIcon': notificationIcon,
        'sidebarStyle': sidebarStyle,
        'headerStyle': headerStyle,
        'sidebarBackgroundColor': sidebarBackgroundColor,
        'headerBackgroundColor': headerBackgroundColor,
        'showAcademicYearFooter': showAcademicYearFooter,
        'showAiButtonInHeader': showAiButtonInHeader,
      };

  factory BrandingConfig.fromJson(Map<String, dynamic> json) => BrandingConfig(
        logo: json['logo'] as String? ?? 'assets/images/logo.png',
        aiLogo: json['aiLogo'] as String? ?? '',
        favicon: json['favicon'] as String? ?? 'assets/images/logo.png',
        primaryColorHex: json['primaryColorHex'] as String? ?? '#CD7F32',
        secondaryColorHex: json['secondaryColorHex'] as String? ?? '#1B4332',
        accentColorHex: json['accentColorHex'] as String? ?? '#E58D52',
        buttonColorHex: json['buttonColorHex'] as String? ?? '',
        buttonTextColorHex: json['buttonTextColorHex'] as String? ?? '',
        textColorHex: json['textColorHex'] as String? ?? '',
        iconColorHex: json['iconColorHex'] as String? ?? '',
        fontFamily: json['fontFamily'] as String? ?? 'Inter',
        loginBackgroundUrl: json['loginBackgroundUrl'] as String? ?? '',
        dashboardBanner: json['dashboardBanner'] as String? ?? '',
        emailHeader: json['emailHeader'] as String? ?? '',
        notificationIcon: json['notificationIcon'] as String? ?? '',
        sidebarStyle: json['sidebarStyle'] as String? ?? 'sage',
        headerStyle: json['headerStyle'] as String? ?? 'minimal',
        sidebarBackgroundColor: json['sidebarBackgroundColor'] as String? ?? '',
        headerBackgroundColor: json['headerBackgroundColor'] as String? ?? '',
        showAcademicYearFooter: json['showAcademicYearFooter'] != false,
        showAiButtonInHeader: json['showAiButtonInHeader'] != false,
      );
}

class Organization {
  final String id;
  final String name;
  final String logo;
  final String favicon;
  final String primaryColor;
  final String secondaryColor;
  final String accentColor;
  final String address;
  final String phone;
  final String email;
  final String website;
  final String timezone;
  final String currency;
  final String language;
  final String schoolType;
  final String status; // active, inactive, suspended
  final String createdAt;
  final String updatedAt;
  final BrandingConfig branding;
  final FeatureConfig features;

  bool get isActive => status.toLowerCase() == 'active';

  const Organization({
    required this.id,
    required this.name,
    this.logo = 'assets/images/logo.png',
    this.favicon = 'assets/images/logo.png',
    this.primaryColor = '#CD7F32',
    this.secondaryColor = '#1B4332',
    this.accentColor = '#E58D52',
    this.address = '123 Education Lane, Knowledge City',
    this.phone = '+1 (555) 000-0000',
    this.email = 'info@mayaschool.edu',
    this.website = 'https://mayaschool.edu',
    this.timezone = 'UTC+3',
    this.currency = 'USD',
    this.language = 'en',
    this.schoolType = 'international_school',
    this.status = 'active',
    this.createdAt = '2025-01-01T00:00:00Z',
    this.updatedAt = '2025-01-01T00:00:00Z',
    this.branding = const BrandingConfig(),
    this.features = const FeatureConfig(),
  });

  Organization copyWith({
    String? id,
    String? name,
    String? logo,
    String? favicon,
    String? primaryColor,
    String? secondaryColor,
    String? accentColor,
    String? address,
    String? phone,
    String? email,
    String? website,
    String? timezone,
    String? currency,
    String? language,
    String? schoolType,
    String? status,
    String? createdAt,
    String? updatedAt,
    BrandingConfig? branding,
    FeatureConfig? features,
  }) {
    final updatedBranding = branding ??
        this.branding.copyWith(
              logo: logo ?? this.logo,
              favicon: favicon ?? this.favicon,
              primaryColorHex: primaryColor ?? this.primaryColor,
              secondaryColorHex: secondaryColor ?? this.secondaryColor,
              accentColorHex: accentColor ?? this.accentColor,
            );

    return Organization(
      id: id ?? this.id,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      favicon: favicon ?? this.favicon,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      accentColor: accentColor ?? this.accentColor,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      website: website ?? this.website,
      timezone: timezone ?? this.timezone,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      schoolType: schoolType ?? this.schoolType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      branding: updatedBranding,
      features: features ?? this.features,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logo': logo,
        'favicon': favicon,
        'primaryColor': primaryColor,
        'secondaryColor': secondaryColor,
        'accentColor': accentColor,
        'address': address,
        'phone': phone,
        'email': email,
        'website': website,
        'timezone': timezone,
        'currency': currency,
        'language': language,
        'schoolType': schoolType,
        'status': status,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'branding': branding.toJson(),
        'features': features.toJson(),
      };

  factory Organization.fromJson(Map<String, dynamic> json) {
    final branding = json['branding'] != null
        ? BrandingConfig.fromJson(json['branding'] as Map<String, dynamic>)
        : BrandingConfig(
            logo: json['logo'] as String? ?? 'assets/images/logo.png',
            favicon: json['favicon'] as String? ?? 'assets/images/logo.png',
            primaryColorHex: json['primaryColor'] as String? ?? '#CD7F32',
            secondaryColorHex: json['secondaryColor'] as String? ?? '#1B4332',
            accentColorHex: json['accentColor'] as String? ?? '#E58D52',
          );

    final features = json['features'] != null
        ? FeatureConfig.fromJson(json['features'] as Map<String, dynamic>)
        : const FeatureConfig();

    return Organization(
      id: json['id'] as String? ?? 'org-maya-default',
      name: json['name'] as String? ?? 'Maya International School',
      logo: json['logo'] as String? ?? branding.logo,
      favicon: json['favicon'] as String? ?? branding.favicon,
      primaryColor: json['primaryColor'] as String? ?? branding.primaryColorHex,
      secondaryColor: json['secondaryColor'] as String? ?? branding.secondaryColorHex,
      accentColor: json['accentColor'] as String? ?? branding.accentColorHex,
      address: json['address'] as String? ?? '123 Education Lane, Knowledge City',
      phone: json['phone'] as String? ?? '+1 (555) 000-0000',
      email: json['email'] as String? ?? 'info@mayaschool.edu',
      website: json['website'] as String? ?? 'https://mayaschool.edu',
      timezone: json['timezone'] as String? ?? 'UTC+3',
      currency: json['currency'] as String? ?? 'USD',
      language: json['language'] as String? ?? 'en',
      schoolType: json['schoolType'] as String? ?? 'international_school',
      status: json['status'] as String? ?? 'active',
      createdAt: json['createdAt'] as String? ?? '2025-01-01T00:00:00Z',
      updatedAt: json['updatedAt'] as String? ?? '2025-01-01T00:00:00Z',
      branding: branding,
      features: features,
    );
  }

  static const defaultMaya = Organization(
    id: 'org-maya-default',
    name: 'Maya International School',
    logo: 'assets/images/logo.png',
    favicon: 'assets/images/logo.png',
    primaryColor: '#CD7F32',
    secondaryColor: '#1B4332',
    accentColor: '#E58D52',
    address: '123 Education Lane, Knowledge City',
    phone: '+1 (555) 000-0000',
    email: 'info@mayaschool.edu',
    website: 'https://mayaschool.edu',
    timezone: 'UTC+3',
    currency: 'USD',
    language: 'en',
    schoolType: 'international_school',
    status: 'active',
    createdAt: '2025-01-01T00:00:00Z',
    updatedAt: '2025-01-01T00:00:00Z',
    branding: BrandingConfig(
      logo: 'assets/images/logo.png',
      favicon: 'assets/images/logo.png',
      primaryColorHex: '#CD7F32',
      secondaryColorHex: '#1B4332',
      accentColorHex: '#E58D52',
    ),
    features: FeatureConfig(),
  );
}
