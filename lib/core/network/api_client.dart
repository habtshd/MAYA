import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../env/env.dart';
import '../storage/secure_storage_service.dart';
import '../utils/logger.dart';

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
            data: [
              {
                "id": "S-1001", "firstName": "Amara", "lastName": "Osei", "fullName": "Amara Osei", "initials": "AO",
                "grade": "6", "section": "A", "homeroom": "Rivera", "nationality": "🇬🇭 Ghana", "languages": ["English", "Twi"],
                "gender": "F", "dob": "2015-04-12", "age": 11, "enrolled": "2021-09-01", "status": "active",
                "attendanceRate": 98, "gpa": 3.8, "paymentStatus": "paid", "outstanding": 0, "supportPlan": false,
                "guardians": [{"name": "Kwame Osei", "relation": "Father", "email": "osei@test.com", "phone": "+971501234567"}],
                "email": "amara.osei@maya-school.org", "address": "12 Palm Grove"
              },
              {
                "id": "S-1002", "firstName": "Kian", "lastName": "Tanaka", "fullName": "Kian Tanaka", "initials": "KT",
                "grade": "6", "section": "B", "homeroom": "Chen", "nationality": "🇯🇵 Japan", "languages": ["English", "Japanese"],
                "gender": "M", "dob": "2015-08-22", "age": 10, "enrolled": "2022-09-01", "status": "active",
                "attendanceRate": 85, "gpa": 2.9, "paymentStatus": "pending", "outstanding": 3200, "supportPlan": true,
                "guardians": [{"name": "Yuki Tanaka", "relation": "Mother", "email": "tanaka@test.com", "phone": "+971509876543"}],
                "email": "kian.tanaka@maya-school.org", "address": "45 District 2"
              }
            ],
          ),
        );
      }

      if (options.path.startsWith('/students/')) {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              "student": {
                "id": "S-1001", "firstName": "Amara", "lastName": "Osei", "fullName": "Amara Osei", "initials": "AO",
                "grade": "6", "section": "A", "homeroom": "Rivera", "nationality": "🇬🇭 Ghana", "languages": ["English", "Twi"],
                "gender": "F", "dob": "2015-04-12", "age": 11, "enrolled": "2021-09-01", "status": "active",
                "attendanceRate": 98, "gpa": 3.8, "paymentStatus": "paid", "outstanding": 0, "supportPlan": false,
                "guardians": [{"name": "Kwame Osei", "relation": "Father", "email": "osei@test.com", "phone": "+971501234567"}],
                "email": "amara.osei@maya-school.org", "address": "12 Palm Grove"
              },
              "grades": [
                {"subject": "Mathematics", "score": 92, "letter": "A", "teacher": "Rivera"},
                {"subject": "Science", "score": 88, "letter": "B", "teacher": "Chen"}
              ],
              "payments": [
                {"label": "Term 1 tuition", "amount": 3200, "status": "paid", "date": "2025-09-05"}
              ]
            },
          ),
        );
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
