class Kpis {
  final int totalStudents;
  final int activeStudents;
  final int totalTeachers;
  final double attendanceToday;
  final double attendanceTrend;
  final int pendingPayments;
  final double outstandingAmount;
  final int supportStudents;
  final int activeClasses;
  final int upcomingEventsCount;
  final int openTasks;

  Kpis({
    required this.totalStudents,
    required this.activeStudents,
    required this.totalTeachers,
    required this.attendanceToday,
    required this.attendanceTrend,
    required this.pendingPayments,
    required this.outstandingAmount,
    required this.supportStudents,
    required this.activeClasses,
    required this.upcomingEventsCount,
    required this.openTasks,
  });

  factory Kpis.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return Kpis(
        totalStudents: 200,
        activeStudents: 195,
        totalTeachers: 28,
        attendanceToday: 94.5,
        attendanceTrend: 1.2,
        pendingPayments: 18,
        outstandingAmount: 12450.0,
        supportStudents: 11,
        activeClasses: 14,
        upcomingEventsCount: 6,
        openTasks: 8,
      );
    }
    return Kpis(
      totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 200,
      activeStudents: (json['activeStudents'] as num?)?.toInt() ?? 195,
      totalTeachers: (json['totalTeachers'] as num?)?.toInt() ?? 28,
      attendanceToday: (json['attendanceToday'] as num?)?.toDouble() ?? 94.5,
      attendanceTrend: (json['attendanceTrend'] as num?)?.toDouble() ?? 1.2,
      pendingPayments: (json['pendingPayments'] as num?)?.toInt() ?? 18,
      outstandingAmount: (json['outstandingAmount'] as num?)?.toDouble() ?? 12450.0,
      supportStudents: (json['supportStudents'] as num?)?.toInt() ?? 11,
      activeClasses: (json['activeClasses'] as num?)?.toInt() ?? 14,
      upcomingEventsCount: (json['upcomingEventsCount'] as num?)?.toInt() ?? 6,
      openTasks: (json['openTasks'] as num?)?.toInt() ?? 8,
    );
  }
}

class TodayScheduleItem {
  final String subject;
  final String grade;
  final String time;
  final String teacher;
  final String room;
  final String status; // "In Progress", "Upcoming", "Completed"

  TodayScheduleItem({
    required this.subject,
    required this.grade,
    required this.time,
    required this.teacher,
    required this.room,
    required this.status,
  });

  factory TodayScheduleItem.fromJson(Map<String, dynamic> json) {
    return TodayScheduleItem(
      subject: json['subject'] as String? ?? 'Class',
      grade: json['grade'] as String? ?? 'General',
      time: json['time'] as String? ?? '09:00 AM',
      teacher: json['teacher'] as String? ?? 'Staff',
      room: json['room'] as String? ?? 'Room 101',
      status: json['status'] as String? ?? 'Upcoming',
    );
  }
}

class AttendanceStats {
  final int present;
  final int absent;
  final int late;
  final double percentage;

  AttendanceStats({
    required this.present,
    required this.absent,
    required this.late,
    required this.percentage,
  });

  factory AttendanceStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AttendanceStats(present: 184, absent: 10, late: 6, percentage: 92.0);
    }
    return AttendanceStats(
      present: (json['present'] as num?)?.toInt() ?? 184,
      absent: (json['absent'] as num?)?.toInt() ?? 10,
      late: (json['late'] as num?)?.toInt() ?? 6,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 92.0,
    );
  }
}

class FinancialOverview {
  final double collectedThisMonth;
  final double pendingPayments;
  final double overduePayments;

  FinancialOverview({
    required this.collectedThisMonth,
    required this.pendingPayments,
    required this.overduePayments,
  });

  factory FinancialOverview.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return FinancialOverview(
        collectedThisMonth: 45200.0,
        pendingPayments: 12450.0,
        overduePayments: 3200.0,
      );
    }
    return FinancialOverview(
      collectedThisMonth: (json['collectedThisMonth'] as num?)?.toDouble() ?? 45200.0,
      pendingPayments: (json['pendingPayments'] as num?)?.toDouble() ?? 12450.0,
      overduePayments: (json['overduePayments'] as num?)?.toDouble() ?? 3200.0,
    );
  }
}

class AlertsCategorized {
  final List<String> critical;
  final List<String> needsAttention;
  final List<String> completed;

  AlertsCategorized({
    required this.critical,
    required this.needsAttention,
    required this.completed,
  });

  factory AlertsCategorized.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AlertsCategorized(
        critical: [
          '3 students have overdue payments',
          '2 teachers have missing reports',
          '1 system issue detected',
        ],
        needsAttention: [
          '5 students have low attendance',
          '8 pending parent requests',
          '4 reports awaiting approval',
        ],
        completed: [
          'Monthly attendance submitted',
          'All classes scheduled',
        ],
      );
    }
    return AlertsCategorized(
      critical: (json['critical'] as List?)?.map((e) => e.toString()).toList() ?? [],
      needsAttention: (json['needsAttention'] as List?)?.map((e) => e.toString()).toList() ?? [],
      completed: (json['completed'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class DashboardAlert {
  final String id;
  final String tone;
  final String title;
  final String body;
  final String cta;

  DashboardAlert({
    required this.id,
    required this.tone,
    required this.title,
    required this.body,
    required this.cta,
  });

  factory DashboardAlert.fromJson(Map<String, dynamic> json) {
    return DashboardAlert(
      id: json['id'] as String? ?? 'al1',
      tone: json['tone'] as String? ?? 'info',
      title: json['title'] as String? ?? 'Alert',
      body: json['body'] as String? ?? '',
      cta: json['cta'] as String? ?? 'View',
    );
  }
}

class DashboardActivity {
  final String id;
  final String kind;
  final String title;
  final String meta;
  final String time;

  DashboardActivity({
    required this.id,
    required this.kind,
    required this.title,
    required this.meta,
    required this.time,
  });

  factory DashboardActivity.fromJson(Map<String, dynamic> json) {
    return DashboardActivity(
      id: json['id'] as String? ?? '1',
      kind: json['kind'] as String? ?? 'general',
      title: json['title'] as String? ?? 'Activity',
      meta: json['meta'] as String? ?? '',
      time: json['time'] as String? ?? 'Just now',
    );
  }
}

class DashboardAnnouncement {
  final String id;
  final String title;
  final String body;
  final String audience;
  final bool pinned;
  final String date;
  final int views;

  DashboardAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.pinned,
    required this.date,
    this.views = 0,
  });

  factory DashboardAnnouncement.fromJson(Map<String, dynamic> json) {
    return DashboardAnnouncement(
      id: json['id'] as String? ?? 'a1',
      title: json['title'] as String? ?? 'Notice',
      body: json['body'] as String? ?? '',
      audience: json['audience'] as String? ?? 'All',
      pinned: json['pinned'] as bool? ?? false,
      date: json['date'] as String? ?? 'Today',
      views: (json['views'] as num?)?.toInt() ?? 42,
    );
  }
}

class DashboardEvent {
  final String id;
  final String title;
  final String when;
  final String tag;

  DashboardEvent({
    required this.id,
    required this.title,
    required this.when,
    required this.tag,
  });

  factory DashboardEvent.fromJson(Map<String, dynamic> json) {
    return DashboardEvent(
      id: json['id'] as String? ?? 'e1',
      title: json['title'] as String? ?? 'Event',
      when: json['when'] as String? ?? 'Upcoming',
      tag: json['tag'] as String? ?? 'General',
    );
  }
}

class ChartData {
  final String label;
  final double value;
  final String? color;

  ChartData({required this.label, required this.value, this.color});

  factory ChartData.fromJson(Map<String, dynamic> json) {
    return ChartData(
      label: json['label'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      color: json['color'] as String?,
    );
  }
}

class SchoolHealthInfo {
  final double healthScore; // e.g. 87.0
  final double retentionRate; // e.g. 94.2
  final String studentTeacherRatio; // e.g. "7.1 : 1"
  final double capacityUtilization; // e.g. 88.5
  final double parentSatisfaction; // e.g. 82.0

  SchoolHealthInfo({
    required this.healthScore,
    required this.retentionRate,
    required this.studentTeacherRatio,
    required this.capacityUtilization,
    required this.parentSatisfaction,
  });

  factory SchoolHealthInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return SchoolHealthInfo(
        healthScore: 87.0,
        retentionRate: 94.2,
        studentTeacherRatio: '7.1 : 1',
        capacityUtilization: 88.5,
        parentSatisfaction: 82.0,
      );
    }
    return SchoolHealthInfo(
      healthScore: (json['healthScore'] as num?)?.toDouble() ?? 87.0,
      retentionRate: (json['retentionRate'] as num?)?.toDouble() ?? 94.2,
      studentTeacherRatio: json['studentTeacherRatio'] as String? ?? '7.1 : 1',
      capacityUtilization: (json['capacityUtilization'] as num?)?.toDouble() ?? 88.5,
      parentSatisfaction: (json['parentSatisfaction'] as num?)?.toDouble() ?? 82.0,
    );
  }
}

class AcademicIntelligence {
  final double mathPerformanceChange; // e.g. -12.0
  final int studentsBelowExpected; // e.g. 14
  final int studentsExceeding; // e.g. 42
  final int interventionNeeded; // e.g. 18
  final String alertMessage;

  AcademicIntelligence({
    required this.mathPerformanceChange,
    required this.studentsBelowExpected,
    required this.studentsExceeding,
    required this.interventionNeeded,
    required this.alertMessage,
  });

  factory AcademicIntelligence.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AcademicIntelligence(
        mathPerformanceChange: -12.0,
        studentsBelowExpected: 14,
        studentsExceeding: 42,
        interventionNeeded: 18,
        alertMessage: 'Grade 6 Mathematics performance decreased by 12% compared with the previous term.',
      );
    }
    return AcademicIntelligence(
      mathPerformanceChange: (json['mathPerformanceChange'] as num?)?.toDouble() ?? -12.0,
      studentsBelowExpected: (json['studentsBelowExpected'] as num?)?.toInt() ?? 14,
      studentsExceeding: (json['studentsExceeding'] as num?)?.toInt() ?? 42,
      interventionNeeded: (json['interventionNeeded'] as num?)?.toInt() ?? 18,
      alertMessage: json['alertMessage'] as String? ?? 'Grade 6 Mathematics performance decreased by 12% compared with the previous term.',
    );
  }
}

class StaffPerformanceSummary {
  final double lessonPlansSubmitted; // e.g. 96.0
  final double reportsSubmitted; // e.g. 91.0
  final double staffAttendance; // e.g. 98.0
  final int classCoverageRate; // e.g. 100

  StaffPerformanceSummary({
    required this.lessonPlansSubmitted,
    required this.reportsSubmitted,
    required this.staffAttendance,
    required this.classCoverageRate,
  });

  factory StaffPerformanceSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return StaffPerformanceSummary(
        lessonPlansSubmitted: 96.0,
        reportsSubmitted: 91.0,
        staffAttendance: 98.0,
        classCoverageRate: 100,
      );
    }
    return StaffPerformanceSummary(
      lessonPlansSubmitted: (json['lessonPlansSubmitted'] as num?)?.toDouble() ?? 96.0,
      reportsSubmitted: (json['reportsSubmitted'] as num?)?.toDouble() ?? 91.0,
      staffAttendance: (json['staffAttendance'] as num?)?.toDouble() ?? 98.0,
      classCoverageRate: (json['classCoverageRate'] as num?)?.toInt() ?? 100,
    );
  }
}

class SafeguardingOverview {
  final int openCases; // e.g. 3
  final int underReview; // e.g. 2
  final int resolvedThisMonth; // e.g. 8
  final String accessPolicy; // e.g. "Strict RBAC · Authorized Personnel Only"

  SafeguardingOverview({
    required this.openCases,
    required this.underReview,
    required this.resolvedThisMonth,
    required this.accessPolicy,
  });

  factory SafeguardingOverview.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return SafeguardingOverview(
        openCases: 3,
        underReview: 2,
        resolvedThisMonth: 8,
        accessPolicy: 'Strict RBAC · Authorized Personnel Only',
      );
    }
    return SafeguardingOverview(
      openCases: (json['openCases'] as num?)?.toInt() ?? 3,
      underReview: (json['underReview'] as num?)?.toInt() ?? 2,
      resolvedThisMonth: (json['resolvedThisMonth'] as num?)?.toInt() ?? 8,
      accessPolicy: json['accessPolicy'] as String? ?? 'Strict RBAC · Authorized Personnel Only',
    );
  }
}

class InclusionSenSummary {
  final int supportPlans; // e.g. 10
  final int activeIeps; // e.g. 8
  final int pendingReviews; // e.g. 2
  final String summaryText;

  InclusionSenSummary({
    required this.supportPlans,
    required this.activeIeps,
    required this.pendingReviews,
    required this.summaryText,
  });

  factory InclusionSenSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return InclusionSenSummary(
        supportPlans: 10,
        activeIeps: 8,
        pendingReviews: 2,
        summaryText: 'Specialist therapy and language accommodations active across Early Years and Primary.',
      );
    }
    return InclusionSenSummary(
      supportPlans: (json['supportPlans'] as num?)?.toInt() ?? 10,
      activeIeps: (json['activeIeps'] as num?)?.toInt() ?? 8,
      pendingReviews: (json['pendingReviews'] as num?)?.toInt() ?? 2,
      summaryText: json['summaryText'] as String? ?? 'Specialist therapy and language accommodations active across Early Years and Primary.',
    );
  }
}

class InternationalCommunityStats {
  final int nationalities; // e.g. 18
  final int homeLanguages; // e.g. 12
  final int ealStudents; // e.g. 24
  final int expiringDocumentsCount; // e.g. 5
  final String complianceAlert;

  InternationalCommunityStats({
    required this.nationalities,
    required this.homeLanguages,
    required this.ealStudents,
    required this.expiringDocumentsCount,
    required this.complianceAlert,
  });

  factory InternationalCommunityStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return InternationalCommunityStats(
        nationalities: 18,
        homeLanguages: 12,
        ealStudents: 24,
        expiringDocumentsCount: 5,
        complianceAlert: '5 student passports/visas expire within 30 days.',
      );
    }
    return InternationalCommunityStats(
      nationalities: (json['nationalities'] as num?)?.toInt() ?? 18,
      homeLanguages: (json['homeLanguages'] as num?)?.toInt() ?? 12,
      ealStudents: (json['ealStudents'] as num?)?.toInt() ?? 24,
      expiringDocumentsCount: (json['expiringDocumentsCount'] as num?)?.toInt() ?? 5,
      complianceAlert: json['complianceAlert'] as String? ?? '5 student passports/visas expire within 30 days.',
    );
  }
}

class OperationsTransportationSummary {
  final int openMaintenanceRequests; // e.g. 7
  final int availableClassrooms; // e.g. 4
  final int equipmentIssues; // e.g. 3
  final String liveBusStatus; // e.g. "Bus 03: Arriving in 8 minutes"

  OperationsTransportationSummary({
    required this.openMaintenanceRequests,
    required this.availableClassrooms,
    required this.equipmentIssues,
    required this.liveBusStatus,
  });

  factory OperationsTransportationSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return OperationsTransportationSummary(
        openMaintenanceRequests: 7,
        availableClassrooms: 4,
        equipmentIssues: 3,
        liveBusStatus: 'Bus 03: Arriving in 8 minutes',
      );
    }
    return OperationsTransportationSummary(
      openMaintenanceRequests: (json['openMaintenanceRequests'] as num?)?.toInt() ?? 7,
      availableClassrooms: (json['availableClassrooms'] as num?)?.toInt() ?? 4,
      equipmentIssues: (json['equipmentIssues'] as num?)?.toInt() ?? 3,
      liveBusStatus: json['liveBusStatus'] as String? ?? 'Bus 03: Arriving in 8 minutes',
    );
  }
}

typedef MayaAiRecommendation = BrightAiRecommendation;

class BrightAiRecommendation {
  final String id;
  final String query; // e.g. "Which students have declining attendance?"
  final String finding;
  final String recommendedAction;
  final String severity; // "critical", "warning", "info"

  BrightAiRecommendation({
    required this.id,
    required this.query,
    required this.finding,
    required this.recommendedAction,
    required this.severity,
  });

  factory BrightAiRecommendation.fromJson(Map<String, dynamic> json) {
    return BrightAiRecommendation(
      id: json['id'] as String? ?? 'ai1',
      query: json['query'] as String? ?? 'Insight',
      finding: json['finding'] as String? ?? '',
      recommendedAction: json['recommendedAction'] as String? ?? '',
      severity: json['severity'] as String? ?? 'info',
    );
  }
}

class DashboardData {
  final Kpis kpis;
  final List<DashboardAlert> alerts;
  final AlertsCategorized alertsCategorized;
  final List<DashboardActivity> recentActivity;
  final List<DashboardAnnouncement> announcements;
  final List<DashboardEvent> upcomingEvents;
  final List<ChartData> attendanceTrend;
  final List<ChartData> enrollmentByGrade;
  final List<ChartData> paymentBreakdown;
  final List<TodayScheduleItem> scheduleToday;
  final AttendanceStats attendanceStats;
  final List<ChartData> studentDistribution;
  final FinancialOverview financialOverview;
  
  // International School Intelligence Areas & BrightAI / MayaAI
  final SchoolHealthInfo healthInfo;
  final AcademicIntelligence academicIntelligence;
  final StaffPerformanceSummary staffSummary;
  final SafeguardingOverview safeguarding;
  final InclusionSenSummary inclusion;
  final InternationalCommunityStats internationalStats;
  final OperationsTransportationSummary operationsSummary;
  final List<BrightAiRecommendation> brightAiRecommendations;

  // New International School Features
  final AdmissionsPipelineSummary admissionsPipeline;
  final MultiCurriculumMetrics multiCurriculum;
  final UniversityCounselingStats universityStats;
  final ExtracurricularEcaSummary ecaSummary;
  final VisaHrTrackingSummary visaHrTracking;
  final MultilingualCommsSummary commsSummary;
  final BoardingStats boardingStats;
  final GlobalAssessments globalAssessments;
  final MinistryCompliance ministryCompliance;
  final AdvancementMetrics advancementMetrics;
  final StaffCPD staffCPD;

  List<BrightAiRecommendation> get mayaAiRecommendations => brightAiRecommendations;

  DashboardData({
    required this.kpis,
    required this.alerts,
    required this.alertsCategorized,
    required this.recentActivity,
    required this.announcements,
    required this.upcomingEvents,
    required this.attendanceTrend,
    required this.enrollmentByGrade,
    required this.paymentBreakdown,
    required this.scheduleToday,
    required this.attendanceStats,
    required this.studentDistribution,
    required this.financialOverview,
    required this.healthInfo,
    required this.academicIntelligence,
    required this.staffSummary,
    required this.safeguarding,
    required this.inclusion,
    required this.internationalStats,
    required this.operationsSummary,
    required this.brightAiRecommendations,
    required this.admissionsPipeline,
    required this.multiCurriculum,
    required this.universityStats,
    required this.ecaSummary,
    required this.visaHrTracking,
    required this.commsSummary,
    required this.boardingStats,
    required this.globalAssessments,
    required this.ministryCompliance,
    required this.advancementMetrics,
    required this.staffCPD,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      kpis: Kpis.fromJson(json['kpis'] as Map<String, dynamic>?),
      alerts: (json['alerts'] as List?)?.map((x) => DashboardAlert.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      alertsCategorized: AlertsCategorized.fromJson(json['alertsCategorized'] as Map<String, dynamic>?),
      recentActivity: (json['recentActivity'] as List?)?.map((x) => DashboardActivity.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      announcements: (json['announcements'] as List?)?.map((x) => DashboardAnnouncement.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      upcomingEvents: (json['upcomingEvents'] as List?)?.map((x) => DashboardEvent.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      attendanceTrend: (json['attendanceTrend'] as List?)?.map((x) => ChartData.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      enrollmentByGrade: (json['enrollmentByGrade'] as List?)?.map((x) => ChartData.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      paymentBreakdown: (json['paymentBreakdown'] as List?)?.map((x) => ChartData.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      scheduleToday: (json['scheduleToday'] as List?)?.map((x) => TodayScheduleItem.fromJson(x as Map<String, dynamic>)).toList() ?? [
        TodayScheduleItem(subject: 'Mathematics', grade: 'Grade 7', time: '09:00 AM', teacher: 'Mr. Rivera', room: 'Room 204', status: 'In Progress'),
        TodayScheduleItem(subject: 'English', grade: 'Grade 5', time: '10:00 AM', teacher: 'Ms. Thorne', room: 'Room 112', status: 'Upcoming'),
        TodayScheduleItem(subject: 'Science', grade: 'Grade 8', time: '11:00 AM', teacher: 'Dr. Vance', room: 'Lab 3', status: 'Upcoming'),
      ],
      attendanceStats: AttendanceStats.fromJson(json['attendanceStats'] as Map<String, dynamic>?),
      studentDistribution: (json['studentDistribution'] as List?)?.map((x) => ChartData.fromJson(x as Map<String, dynamic>)).toList() ?? [
        ChartData(label: 'Early Years', value: 32),
        ChartData(label: 'Primary', value: 78),
        ChartData(label: 'Middle School', value: 54),
        ChartData(label: 'High School', value: 36),
      ],
      financialOverview: FinancialOverview.fromJson(json['financialOverview'] as Map<String, dynamic>?),
      healthInfo: SchoolHealthInfo.fromJson(json['healthInfo'] as Map<String, dynamic>?),
      academicIntelligence: AcademicIntelligence.fromJson(json['academicIntelligence'] as Map<String, dynamic>?),
      staffSummary: StaffPerformanceSummary.fromJson(json['staffSummary'] as Map<String, dynamic>?),
      safeguarding: SafeguardingOverview.fromJson(json['safeguarding'] as Map<String, dynamic>?),
      inclusion: InclusionSenSummary.fromJson(json['inclusion'] as Map<String, dynamic>?),
      internationalStats: InternationalCommunityStats.fromJson(json['internationalStats'] as Map<String, dynamic>?),
      operationsSummary: OperationsTransportationSummary.fromJson(json['operationsSummary'] as Map<String, dynamic>?),
      brightAiRecommendations: (json['brightAiRecommendations'] as List?)?.map((x) => BrightAiRecommendation.fromJson(x as Map<String, dynamic>)).toList() ?? [
        BrightAiRecommendation(
          id: 'ai1',
          query: 'Which students have declining attendance?',
          finding: '5 students in Grade 8 have dropped below 85% attendance over the last 14 days.',
          recommendedAction: 'Trigger automated counselor outreach and schedule parent check-in calls.',
          severity: 'warning',
        ),
        BrightAiRecommendation(
          id: 'ai2',
          query: 'Which grades have declining academic performance?',
          finding: 'Grade 6 Mathematics average decreased by 12% compared to Term 1 assessments.',
          recommendedAction: 'Schedule curriculum review with Head of Mathematics and assign support tutors.',
          severity: 'critical',
        ),
        BrightAiRecommendation(
          id: 'ai3',
          query: 'Which teachers have overdue reports?',
          finding: '2 teachers in Primary Division have not finalized Term 2 progress reports due yesterday.',
          recommendedAction: 'Send polite reminder notice via portal and notify Primary Coordinator.',
          severity: 'info',
        ),
        BrightAiRecommendation(
          id: 'ai4',
          query: 'What are the biggest operational problems this month?',
          finding: 'Air conditioning servicing pending in 3 classrooms; Bus 02 route delayed twice this week.',
          recommendedAction: 'Prioritize HVAC maintenance ticket #104 and adjust Bus 02 morning departure by 10 minutes.',
          severity: 'warning',
        ),
      ],
      admissionsPipeline: AdmissionsPipelineSummary.fromJson(json['admissionsPipeline'] as Map<String, dynamic>?),
      multiCurriculum: MultiCurriculumMetrics.fromJson(json['multiCurriculum'] as Map<String, dynamic>?),
      universityStats: UniversityCounselingStats.fromJson(json['universityStats'] as Map<String, dynamic>?),
      ecaSummary: ExtracurricularEcaSummary.fromJson(json['ecaSummary'] as Map<String, dynamic>?),
      visaHrTracking: VisaHrTrackingSummary.fromJson(json['visaHrTracking'] as Map<String, dynamic>?),
      commsSummary: MultilingualCommsSummary.fromJson(json['commsSummary'] as Map<String, dynamic>?),
      boardingStats: BoardingStats.fromJson(json['boardingStats'] as Map<String, dynamic>?),
      globalAssessments: GlobalAssessments.fromJson(json['globalAssessments'] as Map<String, dynamic>?),
      ministryCompliance: MinistryCompliance.fromJson(json['ministryCompliance'] as Map<String, dynamic>?),
      advancementMetrics: AdvancementMetrics.fromJson(json['advancementMetrics'] as Map<String, dynamic>?),
      staffCPD: StaffCPD.fromJson(json['staffCPD'] as Map<String, dynamic>?),
    );
  }
}

class AdmissionsPipelineSummary {
  final int totalApplications;
  final int waitlistCount;
  final int enrolledThisTerm;
  final String statusAlert;

  AdmissionsPipelineSummary({
    required this.totalApplications,
    required this.waitlistCount,
    required this.enrolledThisTerm,
    required this.statusAlert,
  });

  factory AdmissionsPipelineSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AdmissionsPipelineSummary(
        totalApplications: 145,
        waitlistCount: 32,
        enrolledThisTerm: 18,
        statusAlert: '32 students on Waitlist for Primary Grades',
      );
    }
    return AdmissionsPipelineSummary(
      totalApplications: (json['totalApplications'] as num?)?.toInt() ?? 145,
      waitlistCount: (json['waitlistCount'] as num?)?.toInt() ?? 32,
      enrolledThisTerm: (json['enrolledThisTerm'] as num?)?.toInt() ?? 18,
      statusAlert: json['statusAlert'] as String? ?? '32 students on Waitlist for Primary Grades',
    );
  }
}

class MultiCurriculumMetrics {
  final int ibStudents;
  final int igcseStudents;
  final int apStudents;
  final String highlight;

  MultiCurriculumMetrics({
    required this.ibStudents,
    required this.igcseStudents,
    required this.apStudents,
    required this.highlight,
  });

  factory MultiCurriculumMetrics.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return MultiCurriculumMetrics(
        ibStudents: 120,
        igcseStudents: 215,
        apStudents: 85,
        highlight: 'IB DP average score tracking at 34 points',
      );
    }
    return MultiCurriculumMetrics(
      ibStudents: (json['ibStudents'] as num?)?.toInt() ?? 120,
      igcseStudents: (json['igcseStudents'] as num?)?.toInt() ?? 215,
      apStudents: (json['apStudents'] as num?)?.toInt() ?? 85,
      highlight: json['highlight'] as String? ?? 'IB DP average score tracking at 34 points',
    );
  }
}

class UniversityCounselingStats {
  final int totalOffers;
  final int earlyAdmissions;
  final String topDestinations;

  UniversityCounselingStats({
    required this.totalOffers,
    required this.earlyAdmissions,
    required this.topDestinations,
  });

  factory UniversityCounselingStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return UniversityCounselingStats(
        totalOffers: 85,
        earlyAdmissions: 24,
        topDestinations: 'UK (45%), US (35%), Local (20%)',
      );
    }
    return UniversityCounselingStats(
      totalOffers: (json['totalOffers'] as num?)?.toInt() ?? 85,
      earlyAdmissions: (json['earlyAdmissions'] as num?)?.toInt() ?? 24,
      topDestinations: json['topDestinations'] as String? ?? 'UK (45%), US (35%), Local (20%)',
    );
  }
}

class ExtracurricularEcaSummary {
  final int activeClubs;
  final int studentParticipationPct;
  final int pendingTripConsents;

  ExtracurricularEcaSummary({
    required this.activeClubs,
    required this.studentParticipationPct,
    required this.pendingTripConsents,
  });

  factory ExtracurricularEcaSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return ExtracurricularEcaSummary(
        activeClubs: 42,
        studentParticipationPct: 88,
        pendingTripConsents: 15,
      );
    }
    return ExtracurricularEcaSummary(
      activeClubs: (json['activeClubs'] as num?)?.toInt() ?? 42,
      studentParticipationPct: (json['studentParticipationPct'] as num?)?.toInt() ?? 88,
      pendingTripConsents: (json['pendingTripConsents'] as num?)?.toInt() ?? 15,
    );
  }
}

class VisaHrTrackingSummary {
  final int expiringVisas30Days;
  final int pendingContractRenewals;
  final String housingAllowancesStatus;

  VisaHrTrackingSummary({
    required this.expiringVisas30Days,
    required this.pendingContractRenewals,
    required this.housingAllowancesStatus,
  });

  factory VisaHrTrackingSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return VisaHrTrackingSummary(
        expiringVisas30Days: 4,
        pendingContractRenewals: 12,
        housingAllowancesStatus: 'All Q3 allowances disbursed',
      );
    }
    return VisaHrTrackingSummary(
      expiringVisas30Days: (json['expiringVisas30Days'] as num?)?.toInt() ?? 4,
      pendingContractRenewals: (json['pendingContractRenewals'] as num?)?.toInt() ?? 12,
      housingAllowancesStatus: json['housingAllowancesStatus'] as String? ?? 'All Q3 allowances disbursed',
    );
  }
}

class MultilingualCommsSummary {
  final int activeBroadcasts;
  final int languagesSupported;
  final int pendingTranslations;

  MultilingualCommsSummary({
    required this.activeBroadcasts,
    required this.languagesSupported,
    required this.pendingTranslations,
  });

  factory MultilingualCommsSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return MultilingualCommsSummary(
        activeBroadcasts: 3,
        languagesSupported: 5,
        pendingTranslations: 2,
      );
    }
    return MultilingualCommsSummary(
      activeBroadcasts: (json['activeBroadcasts'] as num?)?.toInt() ?? 3,
      languagesSupported: (json['languagesSupported'] as num?)?.toInt() ?? 5,
      pendingTranslations: (json['pendingTranslations'] as num?)?.toInt() ?? 2,
    );
  }
}

class BoardingStats {
  final int totalCapacity;
  final int currentOccupancy;
  final int activeExeats;
  final int pastoralFlags;

  BoardingStats({
    required this.totalCapacity,
    required this.currentOccupancy,
    required this.activeExeats,
    required this.pastoralFlags,
  });

  factory BoardingStats.fromJson(Map<String, dynamic>? json) {
    return BoardingStats(
      totalCapacity: json?['totalCapacity'] as int? ?? 150,
      currentOccupancy: json?['currentOccupancy'] as int? ?? 135,
      activeExeats: json?['activeExeats'] as int? ?? 12,
      pastoralFlags: json?['pastoralFlags'] as int? ?? 3,
    );
  }
}

class GlobalAssessments {
  final double mapMathPercentile;
  final double mapReadingPercentile;
  final double cat4MeanSAS;
  final String nextTestingWindow;

  GlobalAssessments({
    required this.mapMathPercentile,
    required this.mapReadingPercentile,
    required this.cat4MeanSAS,
    required this.nextTestingWindow,
  });

  factory GlobalAssessments.fromJson(Map<String, dynamic>? json) {
    return GlobalAssessments(
      mapMathPercentile: (json?['mapMathPercentile'] as num?)?.toDouble() ?? 82.5,
      mapReadingPercentile: (json?['mapReadingPercentile'] as num?)?.toDouble() ?? 78.4,
      cat4MeanSAS: (json?['cat4MeanSAS'] as num?)?.toDouble() ?? 112.0,
      nextTestingWindow: json?['nextTestingWindow'] as String? ?? 'Oct 15 - Oct 25',
    );
  }
}

class MinistryCompliance {
  final double expatRatio;
  final double localRatio;
  final String nextAuditDate;
  final bool isHostLanguageCompliant;

  MinistryCompliance({
    required this.expatRatio,
    required this.localRatio,
    required this.nextAuditDate,
    required this.isHostLanguageCompliant,
  });

  factory MinistryCompliance.fromJson(Map<String, dynamic>? json) {
    return MinistryCompliance(
      expatRatio: (json?['expatRatio'] as num?)?.toDouble() ?? 75.0,
      localRatio: (json?['localRatio'] as num?)?.toDouble() ?? 25.0,
      nextAuditDate: json?['nextAuditDate'] as String? ?? '2027-02-14',
      isHostLanguageCompliant: json?['isHostLanguageCompliant'] as bool? ?? true,
    );
  }
}

class AdvancementMetrics {
  final double annualFundTarget;
  final double annualFundRaised;
  final double endowmentTotal;
  final double alumniEngagementRate;

  AdvancementMetrics({
    required this.annualFundTarget,
    required this.annualFundRaised,
    required this.endowmentTotal,
    required this.alumniEngagementRate,
  });

  factory AdvancementMetrics.fromJson(Map<String, dynamic>? json) {
    return AdvancementMetrics(
      annualFundTarget: (json?['annualFundTarget'] as num?)?.toDouble() ?? 2500000.0,
      annualFundRaised: (json?['annualFundRaised'] as num?)?.toDouble() ?? 1850000.0,
      endowmentTotal: (json?['endowmentTotal'] as num?)?.toDouble() ?? 45000000.0,
      alumniEngagementRate: (json?['alumniEngagementRate'] as num?)?.toDouble() ?? 34.5,
    );
  }
}

class StaffCPD {
  final double annualBudget;
  final double budgetSpent;
  final int ibWorkshopsAttended;
  final int certificationsPending;

  StaffCPD({
    required this.annualBudget,
    required this.budgetSpent,
    required this.ibWorkshopsAttended,
    required this.certificationsPending,
  });

  factory StaffCPD.fromJson(Map<String, dynamic>? json) {
    return StaffCPD(
      annualBudget: (json?['annualBudget'] as num?)?.toDouble() ?? 120000.0,
      budgetSpent: (json?['budgetSpent'] as num?)?.toDouble() ?? 75500.0,
      ibWorkshopsAttended: json?['ibWorkshopsAttended'] as int? ?? 42,
      certificationsPending: json?['certificationsPending'] as int? ?? 14,
    );
  }
}
