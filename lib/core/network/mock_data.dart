import 'dart:math';

final List<Map<String, dynamic>> mockStudentsList = List.generate(50, (index) {
  final random = Random(index); // seed to keep it consistent
  final isMale = random.nextBool();
  final firstNamesM = ['Ali', 'Omar', 'Kian', 'James', 'Liam', 'Elias', 'Tariq', 'Noah', 'Zain', 'Luca'];
  final firstNamesF = ['Amara', 'Sophia', 'Layla', 'Mia', 'Aisha', 'Chloe', 'Zoe', 'Fatima', 'Nour', 'Maya'];
  final lastNames = ['Al-Mansoor', 'Tanaka', 'Smith', 'Osei', 'Khan', 'Chen', 'Patel', 'Garcia', 'Müller', 'Kim'];
  
  final fn = isMale ? firstNamesM[random.nextInt(firstNamesM.length)] : firstNamesF[random.nextInt(firstNamesF.length)];
  final ln = lastNames[random.nextInt(lastNames.length)];
  
  final idNum = index + 1;
  final formattedId = 'MY${idNum.toString().padLeft(4, '0')}';
  final grades = ['Early Years', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'];
  final grade = grades[random.nextInt(grades.length)];
  final sections = ['A', 'B', 'C', 'D'];
  
  return {
    "id": formattedId,
    "firstName": fn,
    "lastName": ln,
    "fullName": "$fn $ln",
    "initials": "${fn[0]}${ln[0]}",
    "grade": grade,
    "section": sections[random.nextInt(sections.length)],
    "homeroom": "Room ${100 + random.nextInt(50)}",
    "nationality": ["🇬🇭 Ghana", "🇯🇵 Japan", "🇦🇪 UAE", "🇬🇧 UK", "🇺🇸 USA", "🇮🇳 India", "🇨🇦 Canada"][random.nextInt(7)],
    "languages": ["English", if (random.nextBool()) "Arabic", if (random.nextBool()) "Spanish"],
    "gender": isMale ? "M" : "F",
    "dob": "20${10 + random.nextInt(10)}-0${1 + random.nextInt(9)}-1${random.nextInt(9)}",
    "age": 5 + random.nextInt(13),
    "enrolled": "202${1 + random.nextInt(3)}-09-01",
    "status": random.nextDouble() > 0.1 ? "active" : "inactive",
    "attendanceRate": 80 + random.nextInt(20),
    "gpa": 2.0 + (random.nextDouble() * 2),
    "paymentStatus": random.nextDouble() > 0.2 ? "paid" : "pending",
    "outstanding": random.nextDouble() > 0.8 ? (random.nextInt(5) * 1000).toDouble() : 0.0,
    "supportPlan": random.nextDouble() > 0.8,
    "guardians": [
      {
        "name": "Parent $ln",
        "relation": "Parent",
        "email": "parent.$ln@example.com",
        "phone": "+971 50 123 45$index",
        "isEmergencyContact": true
      }
    ],
    "email": "$fn.$ln@maya-school.org".toLowerCase(),
    "address": "${random.nextInt(100)} Palm Grove, Dubai"
  };
});

Map<String, dynamic> generateMockStudentDetails(String id) {
  final baseStudent = mockStudentsList.firstWhere(
    (s) => s['id'] == id, 
    orElse: () => mockStudentsList[0]
  );

  return {
    "student": baseStudent,
    "grades": [
      {"subject": "Mathematics", "score": 85, "letter": "B", "teacher": "Rivera"},
      {"subject": "Science", "score": 92, "letter": "A", "teacher": "Chen"},
      {"subject": "English Language", "score": 78, "letter": "C", "teacher": "Thorne"},
      {"subject": "History", "score": 88, "letter": "B+", "teacher": "Vance"},
      {"subject": "Physical Education", "score": 95, "letter": "A+", "teacher": "Smith"},
    ],
    "payments": [
      {"label": "Term 1 tuition", "amount": 3200.0, "status": "paid", "date": "2025-09-05"},
      {"label": "Term 2 tuition", "amount": 3200.0, "status": baseStudent["paymentStatus"], "date": "2026-01-15"}
    ],
    "attendanceRecords": [
      {"date": "2026-07-15", "status": "present"},
      {"date": "2026-07-16", "status": "absent", "reason": "Medical"},
      {"date": "2026-07-17", "status": "late", "reason": "Traffic"},
    ],
    "behaviorIncidents": [
      {"date": "2026-06-10", "type": "positive", "description": "Helped a classmate with science project.", "reportedBy": "Mr. Chen"},
      {"date": "2026-05-22", "type": "concern", "description": "Disruptive during reading time.", "reportedBy": "Ms. Thorne"},
    ],
    "supportPlans": baseStudent['supportPlan'] == true ? [
      {
        "id": "SP-101",
        "type": "Learning Support",
        "status": "active",
        "reviewDate": "2026-08-15",
        "goals": ["Improve reading comprehension", "Focus on phonics"],
        "accommodations": ["Extra time on tests", "Seating near front"]
      }
    ] : [],
    "medicalAlerts": [
      {"condition": "Peanut Allergy", "severity": "high", "instructions": "EpiPen in nurse office. Avoid all nuts."},
      {"condition": "Asthma", "severity": "medium", "instructions": "Inhaler kept in student backpack."}
    ],
    "sessions": baseStudent['supportPlan'] == true ? [
      {"date": "2026-07-10", "specialist": "Dr. Sarah", "type": "Speech Therapy", "notes": "Good progress on articulation."},
      {"date": "2026-07-17", "specialist": "Dr. Sarah", "type": "Speech Therapy", "notes": "Struggled slightly with R sounds."}
    ] : [],
    "documents": [
      {"id": "d1", "name": "Passport Copy.pdf", "category": "Enrollment", "uploadDate": "2023-08-01", "expirationDate": "2027-08-01", "url": "#"},
      {"id": "d2", "name": "Medical Clearance.pdf", "category": "Medical", "uploadDate": "2025-09-01", "url": "#"},
    ],
    "timeline": [
      {"date": "2021-09-01", "title": "Enrolled", "description": "Student officially enrolled at Maya.", "category": "admin"},
      {"date": "2023-06-15", "title": "Promoted", "description": "Promoted to next grade level.", "category": "academic"},
      {"date": "2025-11-20", "title": "Parent Meeting", "description": "Term 1 review meeting completed.", "category": "support"}
    ],
    "communications": [
      {"date": "2026-07-01", "sender": "School Admin", "recipient": "Parent", "subject": "Term 2 Welcome", "snippet": "Welcome to term 2. Please find attached..."},
      {"date": "2026-06-15", "sender": "Mr. Rivera", "recipient": "Parent", "subject": "Math Progress", "snippet": "I wanted to share an update on mathematics progress..."}
    ],
    "reports": [
      {"id": "r1", "title": "Term 1 Progress Report", "date": "2025-12-15", "type": "academic", "url": "#"},
      {"id": "r2", "title": "Term 2 Progress Report", "date": "2026-04-15", "type": "academic", "url": "#"}
    ]
  };
}

final List<Map<String, dynamic>> mockTeachersList = List.generate(50, (index) {
  final random = Random(index);
  final isMale = random.nextBool();
  final firstNamesM = ['David', 'Michael', 'James', 'Robert', 'John', 'William', 'Richard', 'Thomas', 'Charles', 'Daniel'];
  final firstNamesF = ['Sarah', 'Emma', 'Olivia', 'Ava', 'Isabella', 'Sophia', 'Mia', 'Charlotte', 'Amelia', 'Harper'];
  final lastNames = ['Smith', 'Johnson', 'Williams', 'Jones', 'Brown', 'Davis', 'Miller', 'Wilson', 'Moore', 'Taylor'];
  
  final fn = isMale ? firstNamesM[random.nextInt(firstNamesM.length)] : firstNamesF[random.nextInt(firstNamesF.length)];
  final ln = lastNames[random.nextInt(lastNames.length)];
  
  final idNum = index + 1;
  final formattedId = 'MIS-T-${idNum.toString().padLeft(3, '0')}';
  final departments = ['Mathematics', 'Science', 'English', 'History', 'Physical Education', 'Arts', 'Languages'];
  final dept = departments[random.nextInt(departments.length)];
  
  return {
    "id": formattedId,
    "firstName": fn,
    "lastName": ln,
    "fullName": "$fn $ln",
    "initials": "${fn[0]}${ln[0]}",
    "avatarUrl": "",
    "email": "$fn.$ln@maya-school.org".toLowerCase(),
    "phone": "+971 50 987 65$index",
    "jobTitle": "Senior Teacher",
    "department": dept,
    "employmentStatus": random.nextDouble() > 0.2 ? "Full-time" : "Part-time",
    "availability": random.nextDouble() > 0.1 ? "Available" : "On Leave",
    "status": random.nextDouble() > 0.1 ? "active" : "inactive",
    "dateJoined": "20${15 + random.nextInt(10)}-0${1 + random.nextInt(9)}-1${random.nextInt(9)}",
    "workLocation": "Main Campus",
    "subjectsTaught": [dept],
    "gradeLevels": ["Grade ${5 + random.nextInt(5)}", "Grade ${5 + random.nextInt(5)}"],
    "teachingLoadHours": 15 + random.nextInt(10),
    "assignedClassesCount": 3 + random.nextInt(4),
  };
});

List<Map<String, dynamic>> generateTeachers(int count) {
  return mockTeachersList.take(count).toList();
}

Map<String, dynamic> generateTeacherDetails(String id) {
  final baseTeacher = mockTeachersList.firstWhere(
    (t) => t['id'] == id, 
    orElse: () => mockTeachersList[0]
  );

  return {
    "teacher": baseTeacher,
    "assignments": [
      {"subject": baseTeacher["department"], "grade": "Grade 5", "className": "5A", "studentCount": 24, "academicYear": "2026-2027"},
      {"subject": baseTeacher["department"], "grade": "Grade 6", "className": "6B", "studentCount": 22, "academicYear": "2026-2027"},
    ],
    "schedule": [
      {"day": "Monday", "time": "08:00 AM", "className": "5A", "subject": baseTeacher["department"], "room": "Room 101", "type": "upcoming"},
      {"day": "Monday", "time": "10:00 AM", "className": "6B", "subject": baseTeacher["department"], "room": "Room 102", "type": "upcoming"},
    ],
    "performance": {
      "lessonPlanCompletion": 95,
      "reportSubmission": 90,
      "attendanceRate": 98,
      "lastEvaluationDate": "2026-05-10",
      "evaluationSummary": "Excellent classroom management and student engagement."
    },
    "professionalDevelopment": [
      {"title": "Child Safeguarding Training", "date": "2026-01-15", "status": "completed"},
      {"title": "Advanced Pedagogy", "date": "2026-08-20", "status": "upcoming"},
    ],
    "leaveRecords": [
      {"type": "Sick Leave", "startDate": "2026-03-10", "endDate": "2026-03-12", "status": "completed", "reason": "Flu"},
    ],
    "documents": [
      {"id": "doc1", "name": "Teaching License.pdf", "type": "License", "uploadDate": "2020-08-15", "expirationDate": "2030-08-15", "status": "verified"},
    ],
    "timeline": [
      {"date": "2020-08-15", "title": "Joined Maya International School", "description": "Hired as a Full-time teacher."},
    ]
  };
}

Map<String, dynamic> get mockDashboardData {
  final totalStudents = mockStudentsList.length;
  final activeStudents = mockStudentsList.where((s) => s['status'] == 'active').length;
  final totalTeachers = mockTeachersList.length;
  final pendingPayments = mockStudentsList.where((s) => s['paymentStatus'] == 'pending').length;
  final outstandingAmount = mockStudentsList.fold(0.0, (sum, s) => sum + (s['outstanding'] as num));

  return {
    "kpis": {
      "totalStudents": totalStudents,
      "activeStudents": activeStudents,
      "totalTeachers": totalTeachers,
      "attendanceToday": 94.5,
      "attendanceTrend": 1.2,
      "pendingPayments": pendingPayments,
      "outstandingAmount": outstandingAmount,
      "supportStudents": mockStudentsList.where((s) => s['supportPlan'] == true).length,
      "activeClasses": 14,
      "upcomingEventsCount": 6,
      "openTasks": 8
    },
    "scheduleToday": [
      {"subject": "Mathematics", "grade": "Grade 7", "time": "09:00 AM", "teacher": "Mr. Rivera", "room": "Room 204", "status": "In Progress"},
      {"subject": "English", "grade": "Grade 5", "time": "10:00 AM", "teacher": "Ms. Thorne", "room": "Room 112", "status": "Upcoming"},
      {"subject": "Science", "grade": "Grade 8", "time": "11:00 AM", "teacher": "Dr. Vance", "room": "Lab 3", "status": "Upcoming"},
      {"subject": "Early Years Art", "grade": "Early Years", "time": "01:30 PM", "teacher": "Ms. Chen", "room": "Studio A", "status": "Upcoming"}
    ],
    "attendanceStats": {
      "present": (totalStudents * 0.92).round(),
      "absent": (totalStudents * 0.05).round(),
      "late": (totalStudents * 0.03).round(),
      "percentage": 92.0
    },
    "studentDistribution": [
      {"label": "Early Years", "value": (totalStudents * 0.16).round().toDouble()},
      {"label": "Primary", "value": (totalStudents * 0.39).round().toDouble()},
      {"label": "Middle School", "value": (totalStudents * 0.27).round().toDouble()},
      {"label": "High School", "value": (totalStudents * 0.18).round().toDouble()}
    ],
    "financialOverview": {
      "collectedThisMonth": 45200.0,
      "pendingPayments": outstandingAmount,
      "overduePayments": outstandingAmount > 3200 ? 3200.0 : outstandingAmount
    },
    "alertsCategorized": {
      "critical": [
        "$pendingPayments students have overdue payments",
        "2 teachers have missing reports",
        "1 system issue detected"
      ],
      "needsAttention": [
        "5 students have low attendance",
        "8 pending parent requests",
        "4 reports awaiting approval"
      ],
      "completed": [
        "Monthly attendance submitted",
        "All classes scheduled"
      ]
    },
    "alerts": [
      {"id": "al1", "tone": "destructive", "title": "$pendingPayments overdue tuition accounts", "body": "\$${outstandingAmount.toStringAsFixed(0)} overdue payments requiring follow-up.", "cta": "Review"},
      {"id": "al2", "tone": "warning", "title": "5 students with low attendance", "body": "Weekly attendance dropped below 85% threshold.", "cta": "Open"},
      {"id": "al3", "tone": "info", "title": "4 reports awaiting approval", "body": "Term 2 teacher assessments submitted for review.", "cta": "Approve"}
    ],
    "recentActivity": [
      {"id": "1", "kind": "registration", "title": "New student registered — Sophia Al-Mansoor", "meta": "Grade 5 · Primary Division", "time": "10:32 AM"},
      {"id": "2", "kind": "report", "title": "Teacher submitted Grade 5 report", "meta": "Mr. Rivera · Term 2 assessment", "time": "10:15 AM"},
      {"id": "3", "kind": "message", "title": "Parent sent a message — Re: School transportation", "meta": "Mrs. Thorne · Inquiry", "time": "09:48 AM"},
      {"id": "4", "kind": "payment", "title": "Payment received — \$1,450 tuition installment", "meta": "Al-Farsi account · Online Portal", "time": "09:30 AM"},
      {"id": "5", "kind": "announcement", "title": "Announcement published — Parent-Teacher Meeting", "meta": "Sent to all parents · 42 views", "time": "09:12 AM"}
    ],
    "announcements": [
      {"id": "a1", "title": "📢 Parent-Teacher Meeting", "body": "📅 July 25, 2026 — Term 2 discussions.\n👥 42 parents have viewed this announcement.", "audience": "All parents", "pinned": true, "date": "July 25, 2026", "views": 42},
      {"id": "a2", "title": "🎭 Winter Concert Auditions", "body": "Auditions open for Year 3 to Year 6 in the main hall.", "audience": "Students & staff", "pinned": false, "date": "July 28, 2026", "views": 85}
    ],
    "upcomingEvents": [
      {"id": "e1", "title": "Parent-Teacher Meeting", "when": "July 25, 2026 · 14:00", "tag": "Academic"},
      {"id": "e2", "title": "Annual Sports Day", "when": "August 2, 2026 · 09:00", "tag": "Event"},
      {"id": "e3", "title": "Term 2 Exam Week", "when": "August 15, 2026 · All week", "tag": "Exams"}
    ],
    "attendanceTrend": [
      {"label": "Mon", "value": 95.1},
      {"label": "Tue", "value": 96.4},
      {"label": "Wed", "value": 94.8},
      {"label": "Thu", "value": 97.2},
      {"label": "Fri", "value": 96.4}
    ],
    "enrollmentByGrade": [
      {"label": "Early", "value": (totalStudents * 0.16).round().toDouble()},
      {"label": "Primary", "value": (totalStudents * 0.39).round().toDouble()},
      {"label": "Middle", "value": (totalStudents * 0.27).round().toDouble()},
      {"label": "High", "value": (totalStudents * 0.18).round().toDouble()}
    ],
    "paymentBreakdown": [
      {"label": "Collected", "value": 45200.0, "color": "0xFF70B35B"},
      {"label": "Pending", "value": outstandingAmount, "color": "0xFFE58D52"},
      {"label": "Overdue", "value": outstandingAmount > 3200 ? 3200.0 : outstandingAmount, "color": "0xFFEF4444"}
    ],
    "healthInfo": {
      "healthScore": 87.0,
      "retentionRate": 94.2,
      "studentTeacherRatio": "${(totalStudents / (totalTeachers == 0 ? 1 : totalTeachers)).toStringAsFixed(1)} : 1",
      "capacityUtilization": 88.5,
      "parentSatisfaction": 82.0
    },
    "academicIntelligence": {
      "mathPerformanceChange": -12.0,
      "studentsBelowExpected": 14,
      "studentsExceeding": 42,
      "interventionNeeded": 18,
      "alertMessage": "Grade 6 Mathematics performance decreased by 12% compared with the previous term."
    },
    "staffSummary": {
      "lessonPlansSubmitted": 96.0,
      "reportsSubmitted": 91.0,
      "staffAttendance": 98.0,
      "classCoverageRate": 100
    },
    "safeguarding": {
      "openCases": 3,
      "underReview": 2,
      "resolvedThisMonth": 8,
      "accessPolicy": "Strict RBAC · Authorized Personnel Only"
    },
    "inclusion": {
      "supportPlans": mockStudentsList.where((s) => s['supportPlan'] == true).length,
      "activeIeps": 8,
      "pendingReviews": 2,
      "summaryText": "Specialist therapy and language accommodations active across Early Years and Primary."
    },
    "internationalStats": {
      "nationalities": 18,
      "homeLanguages": 12,
      "ealStudents": 24,
      "expiringDocumentsCount": 5,
      "complianceAlert": "5 student passports/visas expire within 30 days."
    },
    "operationsSummary": {
      "openMaintenanceRequests": 7,
      "availableClassrooms": 4,
      "equipmentIssues": 3,
      "liveBusStatus": "Bus 03: Arriving in 8 minutes"
    },
    "brightAiRecommendations": [
      {
        "id": "ai1",
        "query": "Which students have declining attendance?",
        "finding": "5 students in Grade 8 have dropped below 85% attendance over the last 14 days.",
        "recommendedAction": "Trigger automated counselor outreach and schedule parent check-in calls.",
        "severity": "warning"
      },
      {
        "id": "ai2",
        "query": "Which grades have declining academic performance?",
        "finding": "Grade 6 Mathematics average decreased by 12% compared to Term 1 assessments.",
        "recommendedAction": "Schedule curriculum review with Head of Mathematics and assign support tutors.",
        "severity": "critical"
      }
    ]
  };
}

final List<Map<String, dynamic>> mockClassesList = [
  {
    "id": "CLS-001",
    "className": "Grade 6A",
    "classCode": "G6A",
    "gradeLevel": "Grade 6",
    "section": "A",
    "academicYear": "2025-2026",
    "teachers": [
      {
        "id": "TCH-001",
        "name": "Sarah Connor",
        "role": "Homeroom Teacher",
        "avatarUrl": ""
      },
      {
        "id": "TCH-002",
        "name": "Daniel Rivera",
        "role": "Mathematics Teacher",
        "avatarUrl": ""
      }
    ],
    "studentCount": 24,
    "capacity": 25,
    "room": "Room 101",
    "subjects": ["Mathematics", "Science", "English", "History"]
  },
  {
    "id": "CLS-002",
    "className": "Grade 6B",
    "classCode": "G6B",
    "gradeLevel": "Grade 6",
    "section": "B",
    "academicYear": "2025-2026",
    "teachers": [
      {
        "id": "TCH-003",
        "name": "Marcus Aurelius",
        "role": "Homeroom Teacher",
        "avatarUrl": ""
      }
    ],
    "studentCount": 22,
    "capacity": 25,
    "room": "Room 102",
    "subjects": ["Mathematics", "Science", "English", "Geography"]
  }
];

final List<Map<String, dynamic>> mockNotificationsList = [
  {
    "id": "notif1",
    "title": "Welcome to Maya Platform",
    "body": "Your account has been successfully set up.",
    "time": "Just now",
    "unread": true,
  },
  {
    "id": "notif2",
    "title": "New Assignment",
    "body": "Mathematics Chapter 5 assignment has been published.",
    "time": "2 hours ago",
    "unread": true,
  },
  {
    "id": "notif3",
    "title": "Meeting Reminder",
    "body": "Parent-Teacher meeting scheduled for tomorrow at 10:00 AM.",
    "time": "1 day ago",
    "unread": false,
  }
];

final List<Map<String, dynamic>> mockChatRoomsList = [
  {
    "id": "room1",
    "name": "Sarah Connor",
    "lastMessage": "See you in class tomorrow!",
    "lastMessageTime": "10:30 AM",
    "unreadCount": 2,
    "isGroup": false,
  },
  {
    "id": "room2",
    "name": "Grade 6 Parents Group",
    "lastMessage": "Please check the updated timetable.",
    "lastMessageTime": "Yesterday",
    "unreadCount": 0,
    "isGroup": true,
  }
];

final Map<String, List<Map<String, dynamic>>> mockChatMessagesMap = {
  "room1": [
    {
      "id": "msg1",
      "roomId": "room1",
      "senderId": "TCH-001",
      "text": "Hello, don't forget the assignment is due.",
      "timestamp": "10:25 AM",
      "isMe": false,
      "read": true,
    },
    {
      "id": "msg2",
      "roomId": "room1",
      "senderId": "me",
      "text": "I will submit it today. Thanks!",
      "timestamp": "10:28 AM",
      "isMe": true,
      "read": true,
    },
    {
      "id": "msg3",
      "roomId": "room1",
      "senderId": "TCH-001",
      "text": "See you in class tomorrow!",
      "timestamp": "10:30 AM",
      "isMe": false,
      "read": false,
    }
  ],
  "room2": [
    {
      "id": "msg4",
      "roomId": "room2",
      "senderId": "TCH-002",
      "text": "Please check the updated timetable.",
      "timestamp": "Yesterday",
      "isMe": false,
      "read": true,
    }
  ]
};
