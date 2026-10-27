class TeachingAssignment {
  final String subject;
  final String grade;
  final String className;
  final int studentCount;
  final String academicYear;

  TeachingAssignment({
    required this.subject,
    required this.grade,
    required this.className,
    required this.studentCount,
    required this.academicYear,
  });

  factory TeachingAssignment.fromJson(Map<String, dynamic> json) {
    return TeachingAssignment(
      subject: json['subject'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      className: json['className'] as String? ?? '',
      studentCount: json['studentCount'] as int? ?? 0,
      academicYear: json['academicYear'] as String? ?? '',
    );
  }
}

class ProfessionalDevelopment {
  final String title;
  final String date;
  final String status; // completed, upcoming, due_soon
  final String? certificateUrl;

  ProfessionalDevelopment({
    required this.title,
    required this.date,
    required this.status,
    this.certificateUrl,
  });

  factory ProfessionalDevelopment.fromJson(Map<String, dynamic> json) {
    return ProfessionalDevelopment(
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      status: json['status'] as String? ?? 'completed',
      certificateUrl: json['certificateUrl'] as String?,
    );
  }
}

class LeaveRecord {
  final String type;
  final String startDate;
  final String endDate;
  final String status; // pending, approved, rejected, completed
  final String reason;

  LeaveRecord({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.reason,
  });

  factory LeaveRecord.fromJson(Map<String, dynamic> json) {
    return LeaveRecord(
      type: json['type'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      reason: json['reason'] as String? ?? '',
    );
  }
}

class TeacherDocument {
  final String id;
  final String name;
  final String type;
  final String uploadDate;
  final String? expirationDate;
  final String status; // verified, pending, expired

  TeacherDocument({
    required this.id,
    required this.name,
    required this.type,
    required this.uploadDate,
    this.expirationDate,
    required this.status,
  });

  factory TeacherDocument.fromJson(Map<String, dynamic> json) {
    return TeacherDocument(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      uploadDate: json['uploadDate'] as String? ?? '',
      expirationDate: json['expirationDate'] as String?,
      status: json['status'] as String? ?? 'verified',
    );
  }
}

class PerformanceMetrics {
  final int lessonPlanCompletion; // percentage
  final int reportSubmission; // percentage
  final int attendanceRate; // percentage
  final String lastEvaluationDate;
  final String evaluationSummary;

  PerformanceMetrics({
    required this.lessonPlanCompletion,
    required this.reportSubmission,
    required this.attendanceRate,
    required this.lastEvaluationDate,
    required this.evaluationSummary,
  });

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      lessonPlanCompletion: json['lessonPlanCompletion'] as int? ?? 100,
      reportSubmission: json['reportSubmission'] as int? ?? 100,
      attendanceRate: json['attendanceRate'] as int? ?? 100,
      lastEvaluationDate: json['lastEvaluationDate'] as String? ?? '',
      evaluationSummary: json['evaluationSummary'] as String? ?? '',
    );
  }
}

class ClassSchedule {
  final String day;
  final String time;
  final String className;
  final String subject;
  final String room;
  final String type; // upcoming, in_progress, completed, cancelled

  ClassSchedule({
    required this.day,
    required this.time,
    required this.className,
    required this.subject,
    required this.room,
    required this.type,
  });

  factory ClassSchedule.fromJson(Map<String, dynamic> json) {
    return ClassSchedule(
      day: json['day'] as String? ?? '',
      time: json['time'] as String? ?? '',
      className: json['className'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      room: json['room'] as String? ?? '',
      type: json['type'] as String? ?? 'completed',
    );
  }
}

class TeacherTimelineEvent {
  final String date;
  final String title;
  final String description;

  TeacherTimelineEvent({
    required this.date,
    required this.title,
    required this.description,
  });

  factory TeacherTimelineEvent.fromJson(Map<String, dynamic> json) {
    return TeacherTimelineEvent(
      date: json['date'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class CommunicationMessage {
  final String id;
  final String date;
  final String sender;
  final String subject;
  final String snippet;
  final bool isRead;

  CommunicationMessage({
    required this.id,
    required this.date,
    required this.sender,
    required this.subject,
    required this.snippet,
    required this.isRead,
  });

  factory CommunicationMessage.fromJson(Map<String, dynamic> json) {
    return CommunicationMessage(
      id: json['id'] as String? ?? '',
      date: json['date'] as String? ?? '',
      sender: json['sender'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      snippet: json['snippet'] as String? ?? '',
      isRead: json['isRead'] as bool? ?? true,
    );
  }
}

class Teacher {
  final String id;
  final String firstName;
  final String lastName;
  final String preferredName;
  final String fullName;
  final String initials;
  final String avatarUrl;
  final String email;
  final String phone;
  final String jobTitle;
  final String department;
  final String employmentStatus; // Full-time, Part-time
  final String availability; // Available, On Leave, Busy
  final String status; // active, inactive
  final String dateJoined;
  final String workLocation;
  final List<String> subjectsTaught;
  final List<String> gradeLevels;
  final int teachingLoadHours;
  final int assignedClassesCount;
  final String organizationId;

  Teacher({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.preferredName,
    required this.fullName,
    required this.initials,
    required this.avatarUrl,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.department,
    required this.employmentStatus,
    required this.availability,
    required this.status,
    required this.dateJoined,
    required this.workLocation,
    required this.subjectsTaught,
    required this.gradeLevels,
    required this.teachingLoadHours,
    required this.assignedClassesCount,
    this.organizationId = 'org-maya-default',
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    final fn = json['firstName'] as String? ?? '';
    final ln = json['lastName'] as String? ?? '';
    final fallbackFullName = fn.isNotEmpty ? '$fn $ln' : 'Unknown Teacher';
    
    return Teacher(
      id: json['id'] as String? ?? '',
      firstName: fn,
      lastName: ln,
      preferredName: json['preferredName'] as String? ?? fn,
      fullName: json['fullName'] as String? ?? fallbackFullName,
      initials: json['initials'] as String? ?? (fn.isNotEmpty ? fn[0] : ''),
      avatarUrl: json['avatarUrl'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? 'Teacher',
      department: json['department'] as String? ?? 'General',
      employmentStatus: json['employmentStatus'] as String? ?? 'Full-time',
      availability: json['availability'] as String? ?? 'Available',
      status: json['status'] as String? ?? 'active',
      dateJoined: json['dateJoined'] as String? ?? '',
      workLocation: json['workLocation'] as String? ?? 'Main Campus',
      subjectsTaught: (json['subjectsTaught'] as List?)?.map((e) => e.toString()).toList() ?? [],
      gradeLevels: (json['gradeLevels'] as List?)?.map((e) => e.toString()).toList() ?? [],
      teachingLoadHours: json['teachingLoadHours'] as int? ?? 0,
      assignedClassesCount: json['assignedClassesCount'] as int? ?? 0,
      organizationId: json['organizationId'] as String? ?? 'org-maya-default',
    );
  }
}

class TeacherDetails {
  final Teacher teacher;
  final List<TeachingAssignment> assignments;
  final List<ClassSchedule> schedule;
  final PerformanceMetrics performance;
  final List<ProfessionalDevelopment> professionalDevelopment;
  final List<LeaveRecord> leaveRecords;
  final List<TeacherDocument> documents;
  final List<TeacherTimelineEvent> timeline;
  final List<CommunicationMessage> communications;

  TeacherDetails({
    required this.teacher,
    required this.assignments,
    required this.schedule,
    required this.performance,
    required this.professionalDevelopment,
    required this.leaveRecords,
    required this.documents,
    required this.timeline,
    required this.communications,
  });

  factory TeacherDetails.fromJson(Map<String, dynamic> json) {
    return TeacherDetails(
      teacher: Teacher.fromJson(json['teacher'] as Map<String, dynamic>),
      assignments: (json['assignments'] as List?)?.map((x) => TeachingAssignment.fromJson(x)).toList() ?? [],
      schedule: (json['schedule'] as List?)?.map((x) => ClassSchedule.fromJson(x)).toList() ?? [],
      performance: PerformanceMetrics.fromJson(json['performance'] as Map<String, dynamic>? ?? {}),
      professionalDevelopment: (json['professionalDevelopment'] as List?)?.map((x) => ProfessionalDevelopment.fromJson(x)).toList() ?? [],
      leaveRecords: (json['leaveRecords'] as List?)?.map((x) => LeaveRecord.fromJson(x)).toList() ?? [],
      documents: (json['documents'] as List?)?.map((x) => TeacherDocument.fromJson(x)).toList() ?? [],
      timeline: (json['timeline'] as List?)?.map((x) => TeacherTimelineEvent.fromJson(x)).toList() ?? [],
      communications: (json['communications'] as List?)?.map((x) => CommunicationMessage.fromJson(x)).toList() ?? [],
    );
  }
}
