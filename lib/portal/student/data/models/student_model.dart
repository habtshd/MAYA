class Guardian {
  final String name;
  final String relation;
  final String email;
  final String phone;
  final bool isEmergencyContact;
  final String? id;
  final bool isPrimary;

  Guardian({
    required this.name,
    required this.relation,
    required this.email,
    required this.phone,
    this.isEmergencyContact = false,
    this.id,
    this.isPrimary = false,
  });

  factory Guardian.fromJson(Map<String, dynamic> json) {
    return Guardian(
      name: json['name'] as String? ?? 'Unknown',
      relation: json['relation'] as String? ?? 'Guardian',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      isEmergencyContact: json['isEmergencyContact'] as bool? ?? false,
    );
  }

  Guardian copyWith({
    String? name,
    String? relation,
    String? email,
    String? phone,
    bool? isEmergencyContact,
    String? id,
    bool? isPrimary,
  }) {
    return Guardian(
      name: name ?? this.name,
      relation: relation ?? this.relation,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isEmergencyContact: isEmergencyContact ?? this.isEmergencyContact,
      id: id ?? this.id,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

class MedicalRecord {
  final String bloodType;
  final List<String> allergies;
  final List<String> conditions;
  final String notes;
  final String doctorContact;

  MedicalRecord({
    required this.bloodType,
    required this.allergies,
    required this.conditions,
    required this.notes,
    required this.doctorContact,
  });

  MedicalRecord copyWith({
    String? bloodType,
    List<String>? allergies,
    List<String>? conditions,
    String? notes,
    String? doctorContact,
  }) {
    return MedicalRecord(
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      conditions: conditions ?? this.conditions,
      notes: notes ?? this.notes,
      doctorContact: doctorContact ?? this.doctorContact,
    );
  }
}

class SupportRecord {
  final bool hasActivePlan;
  final String type;
  final String nextReviewDate;
  final List<String> goals;
  final List<String> interventions;

  SupportRecord({
    required this.hasActivePlan,
    required this.type,
    required this.nextReviewDate,
    required this.goals,
    required this.interventions,
  });

  SupportRecord copyWith({
    bool? hasActivePlan,
    String? type,
    String? nextReviewDate,
    List<String>? goals,
    List<String>? interventions,
  }) {
    return SupportRecord(
      hasActivePlan: hasActivePlan ?? this.hasActivePlan,
      type: type ?? this.type,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      goals: goals ?? this.goals,
      interventions: interventions ?? this.interventions,
    );
  }
}

class GradeEntry {
  final String subject;
  final int score;
  final String letter;
  final String teacher;

  GradeEntry({required this.subject, required this.score, required this.letter, required this.teacher});

  factory GradeEntry.fromJson(Map<String, dynamic> json) {
    return GradeEntry(
      subject: json['subject'] as String? ?? 'Unknown',
      score: json['score'] as int? ?? 0,
      letter: json['letter'] as String? ?? '-',
      teacher: json['teacher'] as String? ?? 'Unknown',
    );
  }
}

class PaymentEntry {
  final String label;
  final double amount;
  final String status;
  final String date;

  PaymentEntry({required this.label, required this.amount, required this.status, required this.date});

  factory PaymentEntry.fromJson(Map<String, dynamic> json) {
    return PaymentEntry(
      label: json['label'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'unknown',
      date: json['date'] as String? ?? '',
    );
  }
}

class AttendanceRecord {
  final String date;
  final String status; // present, absent, late, excused
  final String? reason;

  AttendanceRecord({required this.date, required this.status, this.reason});

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      date: json['date'] as String? ?? '',
      status: json['status'] as String? ?? 'present',
      reason: json['reason'] as String?,
    );
  }
}

class BehaviorIncident {
  final String date;
  final String type; // positive, negative, concern
  final String description;
  final String reportedBy;

  BehaviorIncident({required this.date, required this.type, required this.description, required this.reportedBy});

  factory BehaviorIncident.fromJson(Map<String, dynamic> json) {
    return BehaviorIncident(
      date: json['date'] as String? ?? '',
      type: json['type'] as String? ?? 'info',
      description: json['description'] as String? ?? '',
      reportedBy: json['reportedBy'] as String? ?? '',
    );
  }
}

class SupportPlan {
  final String id;
  final String type; // IEP, language, therapy
  final String status;
  final String reviewDate;
  final List<String> goals;
  final List<String> accommodations;

  SupportPlan({
    required this.id,
    required this.type,
    required this.status,
    required this.reviewDate,
    required this.goals,
    required this.accommodations,
  });

  factory SupportPlan.fromJson(Map<String, dynamic> json) {
    return SupportPlan(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'General Support',
      status: json['status'] as String? ?? 'active',
      reviewDate: json['reviewDate'] as String? ?? '',
      goals: (json['goals'] as List?)?.map((e) => e.toString()).toList() ?? [],
      accommodations: (json['accommodations'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class MedicalAlert {
  final String condition;
  final String severity; // high, medium, low
  final String instructions;

  MedicalAlert({required this.condition, required this.severity, required this.instructions});

  factory MedicalAlert.fromJson(Map<String, dynamic> json) {
    return MedicalAlert(
      condition: json['condition'] as String? ?? '',
      severity: json['severity'] as String? ?? 'low',
      instructions: json['instructions'] as String? ?? '',
    );
  }
}

class SessionRecord {
  final String date;
  final String specialist;
  final String type;
  final String notes;

  SessionRecord({required this.date, required this.specialist, required this.type, required this.notes});

  factory SessionRecord.fromJson(Map<String, dynamic> json) {
    return SessionRecord(
      date: json['date'] as String? ?? '',
      specialist: json['specialist'] as String? ?? '',
      type: json['type'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}

class DocumentRecord {
  final String id;
  final String name;
  final String category;
  final String uploadDate;
  final String? expirationDate;
  final String url;

  DocumentRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.uploadDate,
    this.expirationDate,
    required this.url,
  });

  factory DocumentRecord.fromJson(Map<String, dynamic> json) {
    return DocumentRecord(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Document',
      category: json['category'] as String? ?? 'General',
      uploadDate: json['uploadDate'] as String? ?? '',
      expirationDate: json['expirationDate'] as String?,
      url: json['url'] as String? ?? '',
    );
  }
}

class TimelineEvent {
  final String date;
  final String title;
  final String description;
  final String category; // academic, admin, support, discipline

  TimelineEvent({required this.date, required this.title, required this.description, required this.category});

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      date: json['date'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'admin',
    );
  }
}

class CommunicationRecord {
  final String date;
  final String sender;
  final String recipient;
  final String subject;
  final String snippet;

  CommunicationRecord({
    required this.date,
    required this.sender,
    required this.recipient,
    required this.subject,
    required this.snippet,
  });

  factory CommunicationRecord.fromJson(Map<String, dynamic> json) {
    return CommunicationRecord(
      date: json['date'] as String? ?? '',
      sender: json['sender'] as String? ?? '',
      recipient: json['recipient'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      snippet: json['snippet'] as String? ?? '',
    );
  }
}

class ReportRecord {
  final String id;
  final String title;
  final String date;
  final String type; // academic, progress, attendance
  final String url;

  ReportRecord({required this.id, required this.title, required this.date, required this.type, required this.url});

  factory ReportRecord.fromJson(Map<String, dynamic> json) {
    return ReportRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      type: json['type'] as String? ?? 'academic',
      url: json['url'] as String? ?? '',
    );
  }
}

class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String preferredName;
  final String fullName;
  final String initials;
  final String avatarUrl;
  final String grade;
  final String section;
  final String homeroom;
  final String nationality;
  final List<String> languages;
  final String gender;
  final String dob;
  final int age;
  final String enrolled;
  final String admissionDate;
  final String status;
  final String academicYear;
  final int attendanceRate;
  final double gpa;
  final String paymentStatus;
  final double outstanding;
  final bool supportPlan;
  final List<Guardian> guardians;
  final String email;
  final String address;
  final String previousSchool;
  final String homeLanguage;
  final String organizationId;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.preferredName,
    required this.fullName,
    required this.initials,
    required this.avatarUrl,
    required this.grade,
    required this.section,
    required this.homeroom,
    required this.nationality,
    required this.languages,
    required this.gender,
    required this.dob,
    required this.age,
    required this.enrolled,
    required this.admissionDate,
    required this.status,
    required this.academicYear,
    required this.attendanceRate,
    required this.gpa,
    required this.paymentStatus,
    required this.outstanding,
    required this.supportPlan,
    required this.guardians,
    required this.email,
    required this.address,
    required this.previousSchool,
    this.homeLanguage = '',
    this.organizationId = 'org-maya-default',
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    final fn = json['firstName'] as String? ?? '';
    final ln = json['lastName'] as String? ?? '';
    final fallbackFullName = fn.isNotEmpty ? '$fn $ln' : 'Unknown Student';
    
    return Student(
      id: json['id'] as String? ?? '',
      firstName: fn,
      lastName: ln,
      preferredName: json['preferredName'] as String? ?? fn,
      fullName: json['fullName'] as String? ?? fallbackFullName,
      initials: json['initials'] as String? ?? (fn.isNotEmpty ? fn[0] : ''),
      avatarUrl: json['avatarUrl'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      section: json['section'] as String? ?? '',
      homeroom: json['homeroom'] as String? ?? '',
      nationality: json['nationality'] as String? ?? '',
      languages: (json['languages'] as List?)?.map((e) => e.toString()).toList() ?? [],
      gender: json['gender'] as String? ?? '',
      dob: json['dob'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      enrolled: json['enrolled'] as String? ?? '',
      admissionDate: json['admissionDate'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      academicYear: json['academicYear'] as String? ?? '2026-2027',
      attendanceRate: json['attendanceRate'] as int? ?? 100,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['paymentStatus'] as String? ?? 'unknown',
      outstanding: (json['outstanding'] as num?)?.toDouble() ?? 0.0,
      supportPlan: json['supportPlan'] as bool? ?? false,
      guardians: (json['guardians'] as List?)?.map((x) => Guardian.fromJson(x as Map<String, dynamic>)).toList() ?? [],
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      previousSchool: json['previousSchool'] as String? ?? '',
      homeLanguage: json['homeLanguage'] as String? ?? '',
      organizationId: json['organizationId'] as String? ?? 'org-maya-default',
    );
  }

  Student copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? preferredName,
    String? fullName,
    String? initials,
    String? avatarUrl,
    String? grade,
    String? section,
    String? homeroom,
    String? nationality,
    List<String>? languages,
    String? gender,
    String? dob,
    int? age,
    String? enrolled,
    String? admissionDate,
    String? status,
    String? academicYear,
    int? attendanceRate,
    double? gpa,
    String? paymentStatus,
    double? outstanding,
    bool? supportPlan,
    List<Guardian>? guardians,
    String? email,
    String? address,
    String? previousSchool,
    String? homeLanguage,
    String? organizationId,
  }) {
    return Student(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      preferredName: preferredName ?? this.preferredName,
      fullName: fullName ?? this.fullName,
      initials: initials ?? this.initials,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      homeroom: homeroom ?? this.homeroom,
      nationality: nationality ?? this.nationality,
      languages: languages ?? this.languages,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      age: age ?? this.age,
      enrolled: enrolled ?? this.enrolled,
      admissionDate: admissionDate ?? this.admissionDate,
      status: status ?? this.status,
      academicYear: academicYear ?? this.academicYear,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      gpa: gpa ?? this.gpa,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      outstanding: outstanding ?? this.outstanding,
      supportPlan: supportPlan ?? this.supportPlan,
      guardians: guardians ?? this.guardians,
      email: email ?? this.email,
      address: address ?? this.address,
      previousSchool: previousSchool ?? this.previousSchool,
      homeLanguage: homeLanguage ?? this.homeLanguage,
      organizationId: organizationId ?? this.organizationId,
    );
  }
}

class StudentDetails {
  final Student student;
  final List<GradeEntry> grades;
  final List<PaymentEntry> payments;
  final List<AttendanceRecord> attendanceRecords;
  final List<BehaviorIncident> behaviorIncidents;
  final List<SupportPlan> supportPlans;
  final List<MedicalAlert> medicalAlerts;
  final List<SessionRecord> sessions;
  final List<DocumentRecord> documents;
  final List<TimelineEvent> timeline;
  final List<CommunicationRecord> communications;
  final List<ReportRecord> reports;
  final MedicalRecord medical;
  final SupportRecord support;

  StudentDetails({
    required this.student,
    required this.grades,
    required this.payments,
    required this.attendanceRecords,
    required this.behaviorIncidents,
    required this.supportPlans,
    required this.medicalAlerts,
    required this.sessions,
    required this.documents,
    required this.timeline,
    required this.communications,
    required this.reports,
    MedicalRecord? medical,
    SupportRecord? support,
  }) : medical = medical ?? MedicalRecord(bloodType: '', allergies: [], conditions: [], notes: '', doctorContact: ''),
       support = support ?? SupportRecord(hasActivePlan: false, type: '', nextReviewDate: '', goals: [], interventions: []);

  factory StudentDetails.fromJson(Map<String, dynamic> json) {
    return StudentDetails(
      student: Student.fromJson(json['student'] as Map<String, dynamic>),
      grades: (json['grades'] as List?)?.map((x) => GradeEntry.fromJson(x)).toList() ?? [],
      payments: (json['payments'] as List?)?.map((x) => PaymentEntry.fromJson(x)).toList() ?? [],
      attendanceRecords: (json['attendanceRecords'] as List?)?.map((x) => AttendanceRecord.fromJson(x)).toList() ?? [],
      behaviorIncidents: (json['behaviorIncidents'] as List?)?.map((x) => BehaviorIncident.fromJson(x)).toList() ?? [],
      supportPlans: (json['supportPlans'] as List?)?.map((x) => SupportPlan.fromJson(x)).toList() ?? [],
      medicalAlerts: (json['medicalAlerts'] as List?)?.map((x) => MedicalAlert.fromJson(x)).toList() ?? [],
      sessions: (json['sessions'] as List?)?.map((x) => SessionRecord.fromJson(x)).toList() ?? [],
      documents: (json['documents'] as List?)?.map((x) => DocumentRecord.fromJson(x)).toList() ?? [],
      timeline: (json['timeline'] as List?)?.map((x) => TimelineEvent.fromJson(x)).toList() ?? [],
      communications: (json['communications'] as List?)?.map((x) => CommunicationRecord.fromJson(x)).toList() ?? [],
      reports: (json['reports'] as List?)?.map((x) => ReportRecord.fromJson(x)).toList() ?? [],
    );
  }

  StudentDetails copyWith({
    Student? student,
    List<GradeEntry>? grades,
    List<PaymentEntry>? payments,
    List<AttendanceRecord>? attendanceRecords,
    List<BehaviorIncident>? behaviorIncidents,
    List<SupportPlan>? supportPlans,
    List<MedicalAlert>? medicalAlerts,
    List<SessionRecord>? sessions,
    List<DocumentRecord>? documents,
    List<TimelineEvent>? timeline,
    List<CommunicationRecord>? communications,
    List<ReportRecord>? reports,
    MedicalRecord? medical,
    SupportRecord? support,
  }) {
    return StudentDetails(
      student: student ?? this.student,
      grades: grades ?? this.grades,
      payments: payments ?? this.payments,
      attendanceRecords: attendanceRecords ?? this.attendanceRecords,
      behaviorIncidents: behaviorIncidents ?? this.behaviorIncidents,
      supportPlans: supportPlans ?? this.supportPlans,
      medicalAlerts: medicalAlerts ?? this.medicalAlerts,
      sessions: sessions ?? this.sessions,
      documents: documents ?? this.documents,
      timeline: timeline ?? this.timeline,
      communications: communications ?? this.communications,
      reports: reports ?? this.reports,
      medical: medical ?? this.medical,
      support: support ?? this.support,
    );
  }
}
