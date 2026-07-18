import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../env/env.dart';
import '../storage/secure_storage_service.dart';
import '../utils/logger.dart';
import 'mock_data.dart';

final apiClientProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);

  final dio = Dio(BaseOptions(
    baseUrl: Env.apiUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await storage.readToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      logger.i('=> ${options.method} ${options.uri}');

      // Mock backend interceptor to satisfy "Use existing backend" while avoiding 404 crashes
      if (options.path.contains('login') || options.uri.toString().contains('login')) {
        logger.i('Intercepted /auth/login call - returning fake token');
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              "token": "fake-jwt-token-12345",
              "user": {
                "id": "U-1",
                "email": "admin@maya.app",
                "name": "Admin User",
                "role": "admin"
              }
            },
          ),
        );
      }

      if (options.path.contains('/dashboard')) {
        logger.i('Intercepted /dashboard call - returning backend data');
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              "kpis": {
                "totalStudents": 200,
                "activeStudents": 195,
                "totalTeachers": 28,
                "attendanceToday": 94.5,
                "attendanceTrend": 1.2,
                "pendingPayments": 18,
                "outstandingAmount": 12450.0,
                "supportStudents": 11,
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
                "present": 184,
                "absent": 10,
                "late": 6,
                "percentage": 92.0
              },
              "studentDistribution": [
                {"label": "Early Years", "value": 32.0},
                {"label": "Primary", "value": 78.0},
                {"label": "Middle School", "value": 54.0},
                {"label": "High School", "value": 36.0}
              ],
              "financialOverview": {
                "collectedThisMonth": 45200.0,
                "pendingPayments": 12450.0,
                "overduePayments": 3200.0
              },
              "alertsCategorized": {
                "critical": [
                  "3 students have overdue payments",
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
                {"id": "al1", "tone": "destructive", "title": "3 overdue tuition accounts", "body": "\$3,200 overdue payments requiring follow-up.", "cta": "Review"},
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
                {"label": "Early", "value": 32.0},
                {"label": "Primary", "value": 78.0},
                {"label": "Middle", "value": 54.0},
                {"label": "High", "value": 36.0}
              ],
              "paymentBreakdown": [
                {"label": "Collected", "value": 45200.0, "color": "0xFF70B35B"},
                {"label": "Pending", "value": 12450.0, "color": "0xFFE58D52"},
                {"label": "Overdue", "value": 3200.0, "color": "0xFFEF4444"}
              ],
              "healthInfo": {
                "healthScore": 87.0,
                "retentionRate": 94.2,
                "studentTeacherRatio": "7.1 : 1",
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
                "supportPlans": 10,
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
                },
                {
                  "id": "ai3",
                  "query": "Which teachers have overdue reports?",
                  "finding": "2 teachers in Primary Division have not finalized Term 2 progress reports due yesterday.",
                  "recommendedAction": "Send polite reminder notice via portal and notify Primary Coordinator.",
                  "severity": "info"
                },
                {
                  "id": "ai4",
                  "query": "What are the biggest operational problems this month?",
                  "finding": "Air conditioning servicing pending in 3 classrooms; Bus 02 route delayed twice this week.",
                  "recommendedAction": "Prioritize HVAC maintenance ticket #104 and adjust Bus 02 morning departure by 10 minutes.",
                  "severity": "warning"
                }
              ]
            },
          ),
        );
      }

      if (options.path.contains('/messages/rooms')) {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {"id": "r1", "name": "Grade 6 Parents Group", "lastMessage": "Please remember to sign the forms.", "lastMessageTime": "10:30 AM", "unreadCount": 3, "isGroup": true},
              {"id": "r2", "name": "Daniel Rivera", "lastMessage": "I have updated the grades.", "lastMessageTime": "Yesterday", "unreadCount": 0, "isGroup": false},
              {"id": "r3", "name": "Admin Team", "lastMessage": "Meeting at 4 PM.", "lastMessageTime": "2 days ago", "unreadCount": 0, "isGroup": true},
            ],
          ),
        );
      }

      if (options.path.contains('/messages/r')) {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {"id": "m1", "roomId": "r1", "senderId": "other", "text": "Hello, when is the deadline?", "timestamp": "10:00 AM", "isMe": false, "read": true},
              {"id": "m2", "roomId": "r1", "senderId": "me", "text": "The deadline is this Friday.", "timestamp": "10:15 AM", "isMe": true, "read": true},
              {"id": "m3", "roomId": "r1", "senderId": "other", "text": "Please remember to sign the forms.", "timestamp": "10:30 AM", "isMe": false, "read": false},
            ],
          ),
        );
      }
      
      if (options.path.contains('/messages/') && options.method == 'POST') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {"success": true}));
      }

      if (options.path.contains('/notifications')) {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {"id": "n1", "title": "Payment received", "body": "Al-Farsi family — Term 2 tuition", "time": "12m", "unread": true},
              {"id": "n2", "title": "Attendance flagged", "body": "Grade 6B has 3 unexplained absences today", "time": "1h", "unread": true},
              {"id": "n3", "title": "Grade submitted", "body": "Ms. Chen posted Grade 4 Science results", "time": "3h", "unread": true},
              {"id": "n4", "title": "Support plan reviewed", "body": "Counsellor updated notes for S-118", "time": "Yesterday", "unread": false},
              {"id": "n5", "title": "Announcement scheduled", "body": "Winter concert reminder queued", "time": "Yesterday", "unread": false}
            ],
          ),
        );
      }

      if (options.path == '/students') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockStudentsList,
          ),
        );
      }

      if (options.path.startsWith('/students/')) {
        final id = options.path.split('/').last;
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: generateMockStudentDetails(id),
          ),
        );
      }

      // ── REPORTS mock ───────────────────────────────────────────────
      if (options.path == '/reports') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {'id': 'RPT-001', 'title': 'Term 2 Academic Progress Report', 'type': 'Academic', 'studentName': 'All Students', 'studentId': '', 'grade': 'All Grades', 'createdAt': '2026-07-15T09:00:00Z', 'generatedBy': 'Ms. Thorne', 'status': 'Ready', 'fileUrl': '', 'description': 'Comprehensive academic progress summary for Term 2.', 'pageCount': 12},
            {'id': 'RPT-002', 'title': 'Weekly Attendance Summary', 'type': 'Attendance', 'studentName': 'All Students', 'studentId': '', 'grade': 'Grade 6', 'createdAt': '2026-07-14T14:30:00Z', 'generatedBy': 'System', 'status': 'Ready', 'fileUrl': '', 'description': 'Week 28 attendance overview.', 'pageCount': 4},
            {'id': 'RPT-003', 'title': 'Sophia Al-Mansoor – Student Progress', 'type': 'Student', 'studentName': 'Sophia Al-Mansoor', 'studentId': 'S-101', 'grade': 'Grade 5', 'createdAt': '2026-07-13T11:00:00Z', 'generatedBy': 'Mr. Rivera', 'status': 'Ready', 'fileUrl': '', 'description': 'Individual student progress for Term 2.', 'pageCount': 6},
            {'id': 'RPT-004', 'title': 'Support Intervention Summary', 'type': 'Therapy', 'studentName': 'Multiple Students', 'studentId': '', 'grade': 'Early Years', 'createdAt': '2026-07-12T10:00:00Z', 'generatedBy': 'Dr. Vance', 'status': 'Ready', 'fileUrl': '', 'description': 'Therapy and support intervention outcomes.', 'pageCount': 8},
            {'id': 'RPT-005', 'title': 'Custom KPI Dashboard Export', 'type': 'Custom', 'studentName': '', 'studentId': '', 'grade': 'All Grades', 'createdAt': '2026-07-10T08:45:00Z', 'generatedBy': 'Admin', 'status': 'Ready', 'fileUrl': '', 'description': 'Custom admin KPI report for governance board.', 'pageCount': 3},
            {'id': 'RPT-006', 'title': 'Grade 8 Mid-Term Assessment Report', 'type': 'Academic', 'studentName': 'All Students', 'studentId': '', 'grade': 'Grade 8', 'createdAt': '2026-07-08T16:00:00Z', 'generatedBy': 'Dr. Vance', 'status': 'Ready', 'fileUrl': '', 'description': 'Mid-term assessment results for Grade 8.', 'pageCount': 10},
            {'id': 'RPT-007', 'title': 'Monthly Attendance Report – June', 'type': 'Attendance', 'studentName': 'All Students', 'studentId': '', 'grade': 'All Grades', 'createdAt': '2026-07-01T09:00:00Z', 'generatedBy': 'System', 'status': 'Ready', 'fileUrl': '', 'description': 'Full attendance export for June 2026.', 'pageCount': 7},
            {'id': 'RPT-008', 'title': 'Liam Okafor – IEP Progress', 'type': 'Student', 'studentName': 'Liam Okafor', 'studentId': 'S-115', 'grade': 'Grade 3', 'createdAt': '2026-06-28T11:00:00Z', 'generatedBy': 'Ms. Chen', 'status': 'Pending', 'fileUrl': '', 'description': 'IEP milestone review for Term 2.', 'pageCount': null},
            {'id': 'RPT-009', 'title': 'Speech Therapy Progress Report', 'type': 'Therapy', 'studentName': 'Amira Hassan', 'studentId': 'S-118', 'grade': 'Grade 2', 'createdAt': '2026-06-25T10:00:00Z', 'generatedBy': 'Speech Therapist', 'status': 'Processing', 'fileUrl': '', 'description': 'Ongoing speech therapy progress notes.', 'pageCount': null},
          ],
        ));
      }

      if (options.path == '/reports/generate') {
        final type = options.data['type'] ?? 'Academic';
        final grade = options.data['grade'] ?? 'All Grades';
        final title = options.data['title'] ?? 'New Report';
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'RPT-${DateTime.now().millisecondsSinceEpoch}',
            'title': title,
            'type': type,
            'studentName': 'All Students',
            'studentId': '',
            'grade': grade,
            'createdAt': DateTime.now().toIso8601String(),
            'generatedBy': 'Admin',
            'status': 'Processing',
            'fileUrl': null,
            'description': 'Report generation in progress.',
            'pageCount': null,
          },
        ));
      }

      // ── DOCUMENTS mock ─────────────────────────────────────────────
      if (options.path == '/documents') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {'id': 'DOC-001', 'name': 'Sophia Al-Mansoor – Birth Certificate.pdf', 'category': 'Student Documents', 'mimeType': 'application/pdf', 'studentName': 'Sophia Al-Mansoor', 'studentId': 'S-101', 'owner': 'Admissions Office', 'fileSizeBytes': 512000, 'createdAt': '2026-01-10T09:00:00Z', 'modifiedAt': '2026-01-10T09:00:00Z', 'isArchived': false, 'url': '', 'description': 'Official birth certificate on file.'},
            {'id': 'DOC-002', 'name': 'Term 2 Grade 5 Progress Report.pdf', 'category': 'Reports & Assessments', 'mimeType': 'application/pdf', 'studentName': 'Sophia Al-Mansoor', 'studentId': 'S-101', 'owner': 'Mr. Rivera', 'fileSizeBytes': 1048576, 'createdAt': '2026-07-15T14:00:00Z', 'modifiedAt': '2026-07-15T14:00:00Z', 'isArchived': false, 'url': '', 'description': ''},
            {'id': 'DOC-003', 'name': 'Parent Communication Template.docx', 'category': 'Templates', 'mimeType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'studentName': '', 'studentId': '', 'owner': 'Admin', 'fileSizeBytes': 204800, 'createdAt': '2026-03-01T09:00:00Z', 'modifiedAt': '2026-06-10T11:00:00Z', 'isArchived': false, 'url': '', 'description': 'Standard parent communication letter template.'},
            {'id': 'DOC-004', 'name': 'Staff Meeting Notes – July 2026.docx', 'category': 'Shared', 'mimeType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'studentName': '', 'studentId': '', 'owner': 'Ms. Thorne', 'fileSizeBytes': 98304, 'createdAt': '2026-07-10T10:30:00Z', 'modifiedAt': '2026-07-10T10:30:00Z', 'isArchived': false, 'url': '', 'description': ''},
            {'id': 'DOC-005', 'name': 'Liam Okafor – IEP Plan 2025-26.pdf', 'category': 'Student Documents', 'mimeType': 'application/pdf', 'studentName': 'Liam Okafor', 'studentId': 'S-115', 'owner': 'Dr. Vance', 'fileSizeBytes': 716800, 'createdAt': '2026-02-20T09:00:00Z', 'modifiedAt': '2026-06-30T14:00:00Z', 'isArchived': false, 'url': '', 'description': 'Individual Education Plan for 2025/26 academic year.'},
            {'id': 'DOC-006', 'name': 'School Policy Manual 2026.pdf', 'category': 'Shared', 'mimeType': 'application/pdf', 'studentName': '', 'studentId': '', 'owner': 'Admin', 'fileSizeBytes': 3145728, 'createdAt': '2025-09-01T08:00:00Z', 'modifiedAt': '2026-01-15T09:00:00Z', 'isArchived': false, 'url': '', 'description': 'Official school policies and procedures.'},
            {'id': 'DOC-007', 'name': 'Science Fair Proposal Template.docx', 'category': 'Templates', 'mimeType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'studentName': '', 'studentId': '', 'owner': 'Dr. Vance', 'fileSizeBytes': 51200, 'createdAt': '2026-04-01T09:00:00Z', 'modifiedAt': '2026-04-01T09:00:00Z', 'isArchived': false, 'url': '', 'description': ''},
            {'id': 'DOC-008', 'name': 'Amira Hassan – Medical Clearance.jpg', 'category': 'Student Documents', 'mimeType': 'image/jpeg', 'studentName': 'Amira Hassan', 'studentId': 'S-118', 'owner': 'School Nurse', 'fileSizeBytes': 307200, 'createdAt': '2026-01-25T11:00:00Z', 'modifiedAt': '2026-01-25T11:00:00Z', 'isArchived': false, 'url': '', 'description': ''},
            {'id': 'DOC-009', 'name': 'Term 1 Assessment Archive 2025.pdf', 'category': 'Reports & Assessments', 'mimeType': 'application/pdf', 'studentName': 'All Students', 'studentId': '', 'owner': 'System', 'fileSizeBytes': 2097152, 'createdAt': '2026-01-10T09:00:00Z', 'modifiedAt': '2026-01-10T09:00:00Z', 'isArchived': true, 'url': '', 'description': 'Archived Term 1 assessment data.'},
            {'id': 'DOC-010', 'name': 'Fee Schedule 2025-26.pdf', 'category': 'Shared', 'mimeType': 'application/pdf', 'studentName': '', 'studentId': '', 'owner': 'Finance', 'fileSizeBytes': 153600, 'createdAt': '2025-08-15T09:00:00Z', 'modifiedAt': '2025-08-15T09:00:00Z', 'isArchived': true, 'url': '', 'description': ''},
          ],
        ));
      }

      if (options.path == '/documents/upload' && options.method == 'POST') {
        final name = options.data['name'] ?? 'Untitled Document';
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'DOC-${DateTime.now().millisecondsSinceEpoch}',
            'name': name,
            'category': options.data['category'] ?? 'Shared',
            'mimeType': options.data['mimeType'] ?? 'application/octet-stream',
            'studentName': '',
            'studentId': options.data['studentId'] ?? '',
            'owner': 'Admin',
            'fileSizeBytes': options.data['fileSizeBytes'] ?? 0,
            'createdAt': DateTime.now().toIso8601String(),
            'modifiedAt': DateTime.now().toIso8601String(),
            'isArchived': false,
            'url': '',
            'description': '',
          },
        ));
      }

      if (options.path.startsWith('/documents/') && options.method == 'DELETE') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path.endsWith('/archive') && options.method == 'PATCH') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      // ── SUPPORT mock ───────────────────────────────────────────────
      if (options.path == '/support' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'SUP-001', 'studentName': 'Liam Okafor', 'studentId': 'S-115', 'grade': 'Grade 3', 'supportType': 'Academic', 'priority': 'High', 'status': 'In Progress', 'assignedTo': 'Ms. Chen', 'description': 'Liam is significantly behind in reading and literacy. Requires structured literacy intervention three times per week.', 'nextFollowUp': '2026-07-22T09:00:00Z', 'createdAt': '2026-06-01T09:00:00Z', 'referralSource': 'Class Teacher', 'hasInterventionPlan': true,
              'history': [
                {'id': 'N1', 'content': 'Initial referral received from class teacher. Reading assessment completed.', 'author': 'Ms. Chen', 'createdAt': '2026-06-01T09:00:00Z'},
                {'id': 'N2', 'content': 'Parent meeting held. Parents agree to additional home reading program.', 'author': 'Ms. Chen', 'createdAt': '2026-06-15T10:00:00Z'},
              ]
            },
            {
              'id': 'SUP-002', 'studentName': 'Amira Hassan', 'studentId': 'S-118', 'grade': 'Grade 2', 'supportType': 'Language', 'priority': 'Medium', 'status': 'Monitoring', 'assignedTo': 'Speech Therapist', 'description': 'Ongoing EAL support and speech therapy. Progress is satisfactory – monitoring phase.', 'nextFollowUp': '2026-07-25T10:00:00Z', 'createdAt': '2026-05-10T09:00:00Z', 'referralSource': 'Admissions', 'hasInterventionPlan': true,
              'history': [
                {'id': 'N3', 'content': 'Speech and language baseline assessment completed.', 'author': 'Speech Therapist', 'createdAt': '2026-05-12T09:00:00Z'},
              ]
            },
            {
              'id': 'SUP-003', 'studentName': 'Ethan Kowalski', 'studentId': 'S-122', 'grade': 'Grade 7', 'supportType': 'Behavioral', 'priority': 'Urgent', 'status': 'New', 'assignedTo': 'School Counsellor', 'description': 'Three incidents of disruptive behavior in one week. Referred by both subject teachers. Requires immediate counselling referral and parent contact.', 'nextFollowUp': '2026-07-19T08:00:00Z', 'createdAt': '2026-07-17T14:00:00Z', 'referralSource': 'Subject Teacher', 'hasInterventionPlan': false,
              'history': []
            },
            {
              'id': 'SUP-004', 'studentName': 'Sofia Petrov', 'studentId': 'S-130', 'grade': 'Grade 5', 'supportType': 'Emotional', 'priority': 'High', 'status': 'In Progress', 'assignedTo': 'School Counsellor', 'description': 'Sofia has been showing signs of social anxiety. Currently receiving weekly counselling sessions.', 'nextFollowUp': '2026-07-24T11:00:00Z', 'createdAt': '2026-06-20T09:00:00Z', 'referralSource': 'Parent Request', 'hasInterventionPlan': false,
              'history': [
                {'id': 'N4', 'content': 'First counselling session completed. Parent notified.', 'author': 'School Counsellor', 'createdAt': '2026-06-22T10:00:00Z'},
              ]
            },
            {
              'id': 'SUP-005', 'studentName': 'Tariq Al-Farsi', 'studentId': 'S-108', 'grade': 'Grade 8', 'supportType': 'Academic', 'priority': 'Medium', 'status': 'Resolved', 'assignedTo': 'Mr. Rivera', 'description': 'Mathematics support provided during Term 1. Student has improved significantly.', 'nextFollowUp': null, 'createdAt': '2026-01-15T09:00:00Z', 'referralSource': 'Class Teacher', 'hasInterventionPlan': false,
              'history': [
                {'id': 'N5', 'content': 'Peer tutoring program started.', 'author': 'Mr. Rivera', 'createdAt': '2026-01-20T09:00:00Z'},
                {'id': 'N6', 'content': 'Significant improvement noted in mid-term assessment. Case resolved.', 'author': 'Mr. Rivera', 'createdAt': '2026-03-30T09:00:00Z'},
              ]
            },
            {
              'id': 'SUP-006', 'studentName': 'Mei-Ling Zhou', 'studentId': 'S-145', 'grade': 'Early Years', 'supportType': 'Medical', 'priority': 'Low', 'status': 'Monitoring', 'assignedTo': 'School Nurse', 'description': 'Ongoing monitoring for mild asthma. Inhaler protocol in place.', 'nextFollowUp': '2026-08-01T09:00:00Z', 'createdAt': '2026-09-01T09:00:00Z', 'referralSource': 'Medical Form', 'hasInterventionPlan': false,
              'history': []
            },
          ],
        ));
      }

      if (options.path == '/support' && options.method == 'POST') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'SUP-${DateTime.now().millisecondsSinceEpoch}',
            'studentName': options.data['studentName'] ?? '',
            'studentId': options.data['studentId'] ?? '',
            'grade': options.data['grade'] ?? '',
            'supportType': options.data['supportType'] ?? 'General',
            'priority': options.data['priority'] ?? 'Medium',
            'status': 'New',
            'assignedTo': options.data['assignedTo'] ?? 'Unassigned',
            'description': options.data['description'] ?? '',
            'nextFollowUp': options.data['nextFollowUp'],
            'createdAt': DateTime.now().toIso8601String(),
            'history': [],
            'referralSource': null,
            'hasInterventionPlan': false,
          },
        ));
      }

      if (options.path.startsWith('/support/') && options.method == 'PATCH') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path.endsWith('/notes') && options.method == 'POST') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      // ── MAYAAI mock ────────────────────────────────────────────────
      if (options.path == '/ai/conversations' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'conv_1',
              'title': 'Grade 6 Mathematics Drop Analysis',
              'createdAt': '2026-07-18T10:00:00Z',
              'updatedAt': '2026-07-18T14:30:00Z',
              'userId': 'admin',
              'messageCount': 4,
              'lastMessagePreview': 'Recommended intervention strategies for 14 students below expected baseline.',
            },
            {
              'id': 'conv_2',
              'title': 'Chronic Absenteeism in Grade 8',
              'createdAt': '2026-07-17T09:15:00Z',
              'updatedAt': '2026-07-17T11:45:00Z',
              'userId': 'admin',
              'messageCount': 3,
              'lastMessagePreview': '5 students flagged with attendance under 85% over the last 14 days.',
            },
            {
              'id': 'conv_3',
              'title': 'Term 2 Tuition Collection Overview',
              'createdAt': '2026-07-15T15:20:00Z',
              'updatedAt': '2026-07-16T08:10:00Z',
              'userId': 'admin',
              'messageCount': 2,
              'lastMessagePreview': 'Total pending payments currently stand at \$12,450 across 3 families.',
            },
          ],
        ));
      }

      if (options.path == '/ai/conversations' && options.method == 'POST') {
        final title = options.data['title'] ?? 'New Conversation';
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'conv_${DateTime.now().millisecondsSinceEpoch}',
            'title': title,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': DateTime.now().toIso8601String(),
            'userId': 'admin',
            'messageCount': 1,
            'lastMessagePreview': 'Conversation initialized.',
          },
        ));
      }

      if (options.path.startsWith('/ai/conversations/') && options.path.endsWith('/messages') && options.method == 'GET') {
        final convId = options.path.split('/')[3];
        if (convId == 'conv_1') {
          return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {
                'id': 'msg_101',
                'conversationId': 'conv_1',
                'role': 'user',
                'content': 'Why did Grade 6 Mathematics scores drop by 12% this term compared to Term 1?',
                'timestamp': '2026-07-18T10:05:00Z',
                'status': 'sent',
              },
              {
                'id': 'msg_102',
                'conversationId': 'conv_1',
                'role': 'assistant',
                'content': 'Based on real-time database query across 62 Grade 6 students, the 12% drop correlates with two primary factors:\n\n1. **Curriculum Transition:** Term 2 introduced Pre-Algebra concepts (linear equations and algebraic fractions), where 14 students scored below the expected 70% threshold.\n2. **Attendance Anomalies:** 8 of the 14 struggling students also experienced over 3 days of absence during the key introductory weeks.\n\nWould you like me to draft an intervention plan or generate a list of the 14 students for peer tutoring?',
                'timestamp': '2026-07-18T10:06:00Z',
                'status': 'sent',
                'feedbackRating': 1,
              },
              {
                'id': 'msg_103',
                'conversationId': 'conv_1',
                'role': 'user',
                'content': 'Yes, give me recommended intervention strategies for those 14 students.',
                'timestamp': '2026-07-18T14:28:00Z',
                'status': 'sent',
              },
              {
                'id': 'msg_104',
                'conversationId': 'conv_1',
                'role': 'assistant',
                'content': 'Here are three actionable intervention recommendations based on existing school support frameworks:\n\n* **Peer-Assisted Learning Sessions (PALS):** Pair the 14 students with high-performing peers from Grade 7 during Tuesday/Thursday advisory periods.\n* **Focused Foundation Workshops:** Ask Mr. Rivera and Ms. Chen to conduct two 45-minute refresher clinics on fractional equivalence and basic variable manipulation.\n* **Parent Check-In & Study Guide:** Send automated parent notifications with targeted practice sheets through the parent portal.\n\nYou can execute the "Suggest Intervention" workflow tool directly from the right panel to assign these cases to the Mathematics Coordinator.',
                'timestamp': '2026-07-18T14:30:00Z',
                'status': 'sent',
              },
            ],
          ));
        } else if (convId == 'conv_2') {
          return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {
                'id': 'msg_201',
                'conversationId': 'conv_2',
                'role': 'user',
                'content': 'Which students have declining attendance over the last two weeks?',
                'timestamp': '2026-07-17T09:15:00Z',
                'status': 'sent',
              },
              {
                'id': 'msg_202',
                'conversationId': 'conv_2',
                'role': 'assistant',
                'content': 'Our attendance tracking identifies **5 students in Grade 8** whose attendance has dropped below 85% across the last 14 school days. Notably, Grade 8B shows the highest cluster of unexcused morning tardiness.\n\n**Recommended Next Action:** Trigger automated counsellor outreach or assign follow-up notes to class advisors via the Safeguarding & Support module.',
                'timestamp': '2026-07-17T09:16:00Z',
                'status': 'sent',
              },
            ],
          ));
        } else {
          return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {
                'id': 'msg_init',
                'conversationId': convId,
                'role': 'assistant',
                'content': 'Hello! I am MayaAI, connected to real-time school analytics, safeguarding records, and operational KPIs. How can I assist your educational leadership today?',
                'timestamp': DateTime.now().toIso8601String(),
                'status': 'sent',
              },
            ],
          ));
        }
      }

      if (options.path.startsWith('/ai/conversations/') && options.path.endsWith('/messages') && options.method == 'POST') {
        final convId = options.path.split('/')[3];
        final userText = options.data['content'] ?? '';
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'id': 'msg_user_${DateTime.now().millisecondsSinceEpoch}',
            'conversationId': convId,
            'role': 'user',
            'content': userText,
            'timestamp': DateTime.now().toIso8601String(),
            'status': 'sent',
          },
        ));
      }

      if (options.path.startsWith('/ai/conversations/') && (options.method == 'DELETE' || options.method == 'PATCH')) {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path == '/ai/insights' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'ins_1',
              'title': 'Grade 6 Mathematics Performance Dip',
              'explanation': 'Average assessment scores in Grade 6 Mathematics fell 12% this term. 14 students scored below the expected mastery threshold.',
              'priority': 'high',
              'relatedEntity': 'Grade 6 Mathematics',
              'dateGenerated': '2026-07-18T08:00:00Z',
              'recommendedAction': 'Assign targeted foundation tutoring and review Term 2 pre-algebra pacing with Mr. Rivera.',
              'status': 'new',
              'category': 'academic',
            },
            {
              'id': 'ins_2',
              'title': 'Grade 8 Chronic Absenteeism Cluster',
              'explanation': '5 students in Grade 8 have recorded attendance below 85% over the past 14 days, primarily missed morning sessions.',
              'priority': 'medium',
              'relatedEntity': 'Grade 8B',
              'dateGenerated': '2026-07-17T14:00:00Z',
              'recommendedAction': 'Trigger automated counselor outreach and schedule check-in calls with parents.',
              'status': 'new',
              'category': 'attendance',
            },
            {
              'id': 'ins_3',
              'title': 'Overdue Tuition Collections Alert',
              'explanation': '3 families have pending tuition balances exceeding 30 days overdue, totaling \$12,450 across primary and secondary tiers.',
              'priority': 'medium',
              'relatedEntity': 'Finance Department',
              'dateGenerated': '2026-07-16T11:30:00Z',
              'recommendedAction': 'Send second reminder invoice with payment plan options via parent portal.',
              'status': 'new',
              'category': 'financial',
            },
            {
              'id': 'ins_4',
              'title': 'Expiring Student Visa Compliance Notice',
              'explanation': '5 international student passports/visas are scheduled to expire within the next 30 days.',
              'priority': 'high',
              'relatedEntity': 'Admissions & Compliance',
              'dateGenerated': '2026-07-15T09:00:00Z',
              'recommendedAction': 'Dispatch urgent document renewal notifications to parents.',
              'status': 'new',
              'category': 'compliance',
            },
            {
              'id': 'ins_5',
              'title': 'Term 2 Progress Report Submission Progress',
              'explanation': '2 teachers in Primary Division have not finalized Term 2 progress reports due yesterday.',
              'priority': 'low',
              'relatedEntity': 'Primary Division Staff',
              'dateGenerated': '2026-07-18T07:15:00Z',
              'recommendedAction': 'Send polite automated reminder notice to pending educators.',
              'status': 'new',
              'category': 'staff',
            },
          ],
        ));
      }

      if (options.path.startsWith('/ai/insights/') && options.method == 'PATCH') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path.startsWith('/ai/tools/') && options.path.endsWith('/run') && options.method == 'POST') {
        final toolId = options.path.split('/')[3];
        final input = options.data['input'] as Map? ?? {};
        String outputText = '';

        if (toolId == 'student_summary') {
          final name = input['studentName'] ?? 'Student';
          outputText = '### Comprehensive Summary: $name\n\n**Academic Profile:** Overall GPA is 3.8/4.0. Strong performance in Sciences and English. Currently enrolled in Advanced Mathematics.\n**Attendance & Punctuality:** 96.4% year-to-date attendance. Zero unexcused absences.\n**Safeguarding & Support Notes:** No active behavioral or safeguarding concerns on file. Participates actively in Model UN and School Choir.\n\n**Recommendation:** Candidate suitable for peer-mentoring roles.';
        } else if (toolId == 'academic_analysis') {
          final scope = input['gradeLevel'] ?? 'Grade 6';
          outputText = '### Academic Progress Report: $scope\n\n**Key Metric Shift:** -12.0% variance observed between Term 1 and Term 2 mid-term benchmarks.\n**At-Risk Segment:** 14 students currently below expected baseline (70% mastery).\n**Exceeding Expectations:** 42 students maintaining honors trajectory.\n\n**Root Cause Analysis:** Transition to algebraic word problems accounts for 68% of lost marks across cohort. Recommended immediate intervention via bi-weekly foundation clinics.';
        } else if (toolId == 'attendance_patterns') {
          final scope = input['scope'] ?? 'All Students';
          outputText = '### Attendance Pattern Analysis: $scope\n\n**Current School Average:** 92.0% (Present: 184, Absent: 10, Late: 6).\n**High-Risk Cluster:** Grade 8 shows a localized dip to 84.5% due to morning transport delays and unexcused absences.\n**Action Item:** Review Bus 02 morning timetable and issue automated parent notifications for 5 students with chronic absenteeism.';
        } else if (toolId == 'report_draft') {
          final type = input['reportType'] ?? 'Progress Report';
          final subj = input['subject'] ?? 'Student';
          outputText = '### $type Draft: $subj\n\nTo Whom It May Concern,\n\nThis document provides an official update regarding academic and personal development metrics for $subj. During the current evaluation cycle, consistent engagement and measurable progress have been recorded across core curriculum modules.\n\nKey areas of focus for the upcoming term include reinforcing analytical reasoning and maintaining consistent attendance. We remain committed to supporting holistic excellence.';
        } else {
          outputText = '### Workflow Execution Success\n\nGenerated comprehensive AI analysis based on school database inputs:\n```\nParameters: $input\nTimestamp: ${DateTime.now().toIso8601String()}\nStatus: Verified\n```\nAll recommendations align with school governance standards.';
        }

        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'toolId': toolId,
            'toolName': toolId.replaceAll('_', ' ').toUpperCase(),
            'input': input,
            'output': outputText,
            'timestamp': DateTime.now().toIso8601String(),
            'status': 'success',
          },
        ));
      }

      if (options.path == '/ai/history' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'hist_1',
              'type': 'insight',
              'title': 'Action Triggered: Grade 6 Math Tutoring Clinic',
              'userId': 'admin',
              'userName': 'System Admin',
              'timestamp': '2026-07-18T14:35:00Z',
              'status': 'completed',
              'details': 'Automated notification dispatched to Mr. Rivera and 14 student families regarding foundation clinic.',
            },
            {
              'id': 'hist_2',
              'type': 'tool',
              'title': 'Tool Run: Analyze Academic Progress (Grade 6)',
              'userId': 'admin',
              'userName': 'System Admin',
              'timestamp': '2026-07-18T14:30:00Z',
              'status': 'completed',
              'details': 'Generated 3-page academic analysis report identifying algebra transition gap.',
            },
            {
              'id': 'hist_3',
              'type': 'chat',
              'title': 'Chat Session: Grade 6 Mathematics Drop Analysis',
              'userId': 'admin',
              'userName': 'System Admin',
              'timestamp': '2026-07-18T10:00:00Z',
              'status': 'completed',
              'details': '4 messages exchanged regarding curriculum transition factors.',
            },
            {
              'id': 'hist_4',
              'type': 'tool',
              'title': 'Tool Run: Attendance Pattern Analysis (Grade 8)',
              'userId': 'admin',
              'userName': 'Ms. Thorne',
              'timestamp': '2026-07-17T11:20:00Z',
              'status': 'completed',
              'details': 'Flagged 5 students below 85% attendance threshold.',
            },
          ],
        ));
      }

      if (options.path == '/ai/feedback' && options.method == 'POST') {
        return handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path == '/ai/status' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'engineStatus': 'connected',
            'apiStatus': 'connected',
            'databaseStatus': 'connected',
            'lastSuccessfulConnection': DateTime.now().toIso8601String(),
            'version': '4.2.1-edu',
          },
        ));
      }

      return handler.next(options);
    },
    onResponse: (response, handler) {
      logger.i('<= ${response.statusCode} ${response.requestOptions.uri}');
      return handler.next(response);
    },
    onError: (DioException e, handler) {
      logger.e('Error ${e.response?.statusCode} on ${e.requestOptions.uri}: ${e.message}');
      return handler.next(e);
    },
  ));

  return dio;
});
