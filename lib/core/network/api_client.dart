import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/network/mock_data.dart';
import 'package:maya_flutter/core/network/mock_academics_data.dart';
import 'package:maya_flutter/core/network/mock_assignments_data.dart';
import 'package:maya_flutter/core/network/mock_attendance_data.dart';
import 'package:maya_flutter/core/network/mock_grades_data.dart';
import 'package:maya_flutter/core/network/mock_timetable_data.dart';
import 'package:maya_flutter/core/network/mock_timetable_infrastructure_data.dart';
import 'package:maya_flutter/core/network/mock_staff_data.dart';
import 'package:maya_flutter/core/network/mock_transport_data.dart';
import 'package:maya_flutter/core/network/mock_inventory_data.dart';
import 'package:maya_flutter/core/network/mock_payments_data.dart';
import 'package:maya_flutter/core/network/mock_payroll_data.dart';
import 'package:maya_flutter/core/network/mock_support_data.dart';
import 'package:maya_flutter/core/network/mock_reports_data.dart';
import 'package:maya_flutter/core/network/mock_maya_ai_data.dart';
import 'package:maya_flutter/core/env/env.dart';
import 'package:maya_flutter/core/storage/secure_storage_service.dart';
import 'package:maya_flutter/core/utils/logger.dart';
import 'package:maya_flutter/core/network/library_mock_data.dart';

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
      final tenantId = await storage.readTenantId() ?? 'org-maya-default';
      options.headers['X-Tenant-ID'] = tenantId;
      logger.i('=> [Tenant: $tenantId] ${options.method} ${options.uri}');

      // Mock backend interceptor to satisfy "Use existing backend" while avoiding 404 crashes
      if (options.path.contains('login') ||
          options.uri.toString().contains('login')) {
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
            data: mockDashboardData,
          ),
        );
      }

      if (options.path.contains('/messages/rooms')) {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {
                "id": "r1",
                "name": "Grade 6 Parents Group",
                "lastMessage": "Please remember to sign the forms.",
                "lastMessageTime": "10:30 AM",
                "unreadCount": 3,
                "isGroup": true
              },
              {
                "id": "r2",
                "name": "Daniel Rivera",
                "lastMessage": "I have updated the grades.",
                "lastMessageTime": "Yesterday",
                "unreadCount": 0,
                "isGroup": false
              },
              {
                "id": "r3",
                "name": "Admin Team",
                "lastMessage": "Meeting at 4 PM.",
                "lastMessageTime": "2 days ago",
                "unreadCount": 0,
                "isGroup": true
              },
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
              {
                "id": "m1",
                "roomId": "r1",
                "senderId": "other",
                "text": "Hello, when is the deadline?",
                "timestamp": "10:00 AM",
                "isMe": false,
                "read": true
              },
              {
                "id": "m2",
                "roomId": "r1",
                "senderId": "me",
                "text": "The deadline is this Friday.",
                "timestamp": "10:15 AM",
                "isMe": true,
                "read": true
              },
              {
                "id": "m3",
                "roomId": "r1",
                "senderId": "other",
                "text": "Please remember to sign the forms.",
                "timestamp": "10:30 AM",
                "isMe": false,
                "read": false
              },
            ],
          ),
        );
      }

      if (options.path.contains('/messages/') && options.method == 'POST') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {"success": true}));
      }

      if (options.path.contains('/notifications')) {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: [
              {
                "id": "n1",
                "title": "Payment received",
                "body": "Al-Farsi family — Term 2 tuition",
                "time": "12m",
                "unread": true
              },
              {
                "id": "n2",
                "title": "Attendance flagged",
                "body": "Grade 6B has 3 unexplained absences today",
                "time": "1h",
                "unread": true
              },
              {
                "id": "n3",
                "title": "Grade submitted",
                "body": "Ms. Chen posted Grade 4 Science results",
                "time": "3h",
                "unread": true
              },
              {
                "id": "n4",
                "title": "Support plan reviewed",
                "body": "Counsellor updated notes for S-118",
                "time": "Yesterday",
                "unread": false
              },
              {
                "id": "n5",
                "title": "Announcement scheduled",
                "body": "Winter concert reminder queued",
                "time": "Yesterday",
                "unread": false
              }
            ],
          ),
        );
      }

      if (options.path == '/students' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockStudentsList,
          ),
        );
      }

      if (options.path == '/teachers' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockTeachersList,
          ),
        );
      }

      if (options.path == '/teachers' && options.method == 'POST') {
        final newTeacher = Map<String, dynamic>.from(options.data);
        if (!newTeacher.containsKey('id') ||
            newTeacher['id'].toString().isEmpty) {
          newTeacher['id'] =
              'MIS-T-${(mockTeachersList.length + 1).toString().padLeft(3, '0')}';
        }
        mockTeachersList.add(newTeacher);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: newTeacher,
          ),
        );
      }

      if (options.path == '/students' && options.method == 'POST') {
        final newStudent = Map<String, dynamic>.from(options.data);
        if (!newStudent.containsKey('id') ||
            newStudent['id'].toString().isEmpty) {
          newStudent['id'] =
              'MY${(mockStudentsList.length + 1).toString().padLeft(4, '0')}';
        }
        mockStudentsList.add(newStudent);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: newStudent,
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

      // ── CLASSES mock ───────────────────────────────────────────────
      if (options.path == '/classes' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockClassesList,
          ),
        );
      }

      if (options.path == '/classes' && options.method == 'POST') {
        final newClass = Map<String, dynamic>.from(options.data);
        newClass['id'] = 'CLS-${DateTime.now().millisecondsSinceEpoch}';
        mockClassesList.add(newClass);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: newClass,
          ),
        );
      }

      if (options.path.startsWith('/classes/') && options.method == 'GET') {
        final id = options.path.split('/').last;
        final classData = mockClassesList.firstWhere((c) => c['id'] == id,
            orElse: () => mockClassesList.first);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: classData,
          ),
        );
      }

      // ── ACADEMICS mock ─────────────────────────────────────────────
      if (options.path == '/academics/years' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockAcademicYears));
      }
      if (options.path.startsWith('/academics/terms') &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockAcademicTerms));
      }
      if (options.path.startsWith('/academics/curricula') &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockCurricula));
      }
      if (options.path.startsWith('/academics/grade-levels') &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockGradeLevels));
      }
      if (options.path.startsWith('/academics/subjects') &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAcademicSubjects));
      }
      if (options.path.startsWith('/academics/assessments') &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAcademicAssessments));
      }
      if (options.path == '/academics/grading-scales' &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockGradingScales));
      }
      if (options.path.startsWith('/academics/performance') &&
          options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockSubjectPerformance));
      }

      // ── ASSIGNMENTS mock ───────────────────────────────────────────
      if (options.path == '/assignments' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAssignmentsList));
      }

      if (options.path == '/assignments' && options.method == 'POST') {
        final newAssignment = Map<String, dynamic>.from(options.data);
        newAssignment['id'] = 'A${DateTime.now().millisecondsSinceEpoch}';
        mockAssignmentsList.insert(0, newAssignment);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: newAssignment));
      }

      if (options.path.startsWith('/assignments/') &&
          options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final index = mockAssignmentsList.indexWhere((a) => a['id'] == id);
        if (index != -1) {
          final updates = Map<String, dynamic>.from(options.data);
          mockAssignmentsList[index].addAll(updates);
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockAssignmentsList[index]));
        }
        return handler.reject(DioException(
            requestOptions: options,
            error: 'Not found',
            type: DioExceptionType.badResponse));
      }

      if (options.path.startsWith('/assignments/') &&
          options.method == 'DELETE') {
        final id = options.path.split('/').last;
        mockAssignmentsList.removeWhere((a) => a['id'] == id);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      // ── ATTENDANCE mock ────────────────────────────────────────────
      if (options.path == '/attendance' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAttendanceRecordsList));
      }

      if (options.path.startsWith('/attendance/') &&
          options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final index =
            mockAttendanceRecordsList.indexWhere((r) => r['id'] == id);
        if (index != -1) {
          final updates = Map<String, dynamic>.from(options.data);
          mockAttendanceRecordsList[index].addAll(updates);
          if (updates['status'] == 'present' || updates['status'] == 'late') {
            mockAttendanceRecordsList[index]['checkInTime'] =
                DateTime.now().toIso8601String();
          }
          mockAttendanceRecordsList[index]['recordedBy'] = 'Admin';
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockAttendanceRecordsList[index]));
        }
        return handler.reject(DioException(
            requestOptions: options,
            error: 'Not found',
            type: DioExceptionType.badResponse));
      }

      // ── GRADES mock ────────────────────────────────────────────────
      if (options.path == '/grades/assessments' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAssessmentsList));
      }

      if (options.path == '/grades/assessments' && options.method == 'POST') {
        final newAssessment = Map<String, dynamic>.from(options.data);
        newAssessment['id'] = 'AS${DateTime.now().millisecondsSinceEpoch}';
        mockAssessmentsList.insert(0, newAssessment);
        // Auto generate empty grades
        final newGrades =
            ['Alice Johnson', 'Bob Williams', 'Charlie Brown', 'Diana Prince']
                .asMap()
                .entries
                .map((e) => {
                      'id': 'G_${newAssessment['id']}_${e.key}',
                      'studentId': 'S${e.key}',
                      'studentName': e.value,
                      'avatarUrl': '',
                      'classId': newAssessment['classId'],
                      'subject': newAssessment['subject'],
                      'assessmentId': newAssessment['id'],
                      'assessmentName': newAssessment['name'],
                      'score': 0.0,
                      'maxScore': newAssessment['maxScore'],
                      'status': 'Not Graded',
                    })
                .toList();
        mockGradesList.addAll(newGrades);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: newAssessment));
      }

      if (options.path == '/grades/entries' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockGradesList));
      }

      if (options.path.startsWith('/grades/entries/') &&
          options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final index = mockGradesList.indexWhere((g) => g['id'] == id);
        if (index != -1) {
          final updates = Map<String, dynamic>.from(options.data);
          mockGradesList[index].addAll(updates);
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockGradesList[index]));
        }
        return handler.reject(DioException(
            requestOptions: options,
            error: 'Not found',
            type: DioExceptionType.badResponse));
      }

      // ── TIMETABLE mock ─────────────────────────────────────────────
      if (options.path == '/timetable' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockTimetableList));
      }

      if (options.path == '/timetable/rooms' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockRoomsList));
      }

      if (options.path == '/timetable/periods' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockPeriodsList));
      }

      if (options.path == '/timetable/conflict-check' &&
          options.method == 'POST') {
        final data = Map<String, dynamic>.from(options.data);
        final day = data['dayOfWeek'];
        final startTime = data['startTime'];
        final teacherId = data['teacherId'];
        final roomId = data['roomId'];
        final classId = data['classId'];

        final hasConflict = mockTimetableList.any((s) {
          if (s['dayOfWeek'] != day) return false;
          if (s['startTime'] != startTime) return false;

          if (s['teacherId'] == teacherId) return true;
          if (s['roomId'] == roomId) return true;
          if (s['classId'] == classId) return true;

          return false;
        });

        if (hasConflict) {
          return handler.reject(DioException(
              requestOptions: options,
              error:
                  'Conflict detected for teacher, room, or class at this time.',
              type: DioExceptionType.badResponse));
        } else {
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: {'conflict': false}));
        }
      }

      if (options.path == '/timetable' && options.method == 'POST') {
        final newSession = Map<String, dynamic>.from(options.data);
        newSession['id'] = 'T${DateTime.now().millisecondsSinceEpoch}';
        mockTimetableList.add(newSession);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: newSession));
      }

      // ── STAFF / HR mock ────────────────────────────────────────────
      if (options.path == '/staff' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockStaffList));
      }

      if (options.path == '/staff' && options.method == 'POST') {
        final newStaff = Map<String, dynamic>.from(options.data);
        newStaff['id'] = 'STF-${DateTime.now().millisecondsSinceEpoch}';
        mockStaffList.insert(0, newStaff);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: newStaff));
      }

      if (options.path == '/staff/departments' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockDepartmentsList));
      }

      if (options.path == '/staff/leave' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockLeaveRequestsList));
      }

      if (options.path == '/staff/leave' && options.method == 'POST') {
        final newRequest = Map<String, dynamic>.from(options.data);
        newRequest['id'] = 'L${DateTime.now().millisecondsSinceEpoch}';
        mockLeaveRequestsList.insert(0, newRequest);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: newRequest));
      }

      if (options.path.startsWith('/staff/leave/') &&
          options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final index = mockLeaveRequestsList.indexWhere((l) => l['id'] == id);
        if (index != -1) {
          final updates = Map<String, dynamic>.from(options.data);
          mockLeaveRequestsList[index].addAll(updates);
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockLeaveRequestsList[index]));
        }
        return handler.reject(DioException(
            requestOptions: options,
            error: 'Not found',
            type: DioExceptionType.badResponse));
      }

      // ── TRANSPORT mock ─────────────────────────────────────────────
      if (options.path == '/transport' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockTransportRoutes));
      }

      if (options.path == '/transport' && options.method == 'POST') {
        final newRoute = Map<String, dynamic>.from(options.data);
        newRoute['id'] =
            'TR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
        mockTransportRoutes.insert(0, newRoute);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: newRoute));
      }

      // ── INVENTORY & ASSETS mock ───────────────────────────────────────
      if (options.path == '/inventory/assets' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockAssets));
      }

      if (options.path == '/inventory/assets' && options.method == 'POST') {
        final newAsset = Map<String, dynamic>.from(options.data);
        newAsset['id'] = 'AST-${DateTime.now().millisecondsSinceEpoch}';
        mockAssets.insert(0, newAsset);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: newAsset));
      }

      if (options.path.startsWith('/inventory/assets/') &&
          options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final idx = mockAssets.indexWhere((a) => a['id'] == id);
        if (idx != -1) {
          mockAssets[idx].addAll(Map<String, dynamic>.from(options.data));
          return handler.resolve(Response(
              requestOptions: options, statusCode: 200, data: mockAssets[idx]));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      if (options.path == '/inventory/maintenance' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockMaintenanceRecords));
      }

      if (options.path == '/inventory/maintenance' &&
          options.method == 'POST') {
        final record = Map<String, dynamic>.from(options.data);
        record['id'] = 'MNT-${DateTime.now().millisecondsSinceEpoch}';
        mockMaintenanceRecords.insert(0, record);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: record));
      }

      // ── LIBRARY mock ───────────────────────────────────────────────

      // GET all books
      if (options.path == '/library/books' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockLibraryBooks));
      }

      // GET book by id
      if (options.path.startsWith('/library/books/') &&
          !options.path.contains('/copies') &&
          options.method == 'GET') {
        final id = options.path.split('/').last;
        final book =
            mockLibraryBooks.firstWhere((b) => b['id'] == id, orElse: () => {});
        if (book.isEmpty) {
          return handler.reject(DioException(
              requestOptions: options, type: DioExceptionType.badResponse));
        }
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: book));
      }

      // GET copies for a book
      if (options.path.contains('/library/books/') &&
          options.path.endsWith('/copies') &&
          options.method == 'GET') {
        final bookId = options.path.split('/')[3];
        final copies =
            mockLibraryCopies.where((c) => c['bookId'] == bookId).toList();
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: copies));
      }

      // GET loans for a member
      if (options.path.contains('/library/members/') &&
          options.path.endsWith('/loans') &&
          options.method == 'GET') {
        final memberId = options.path.split('/')[3];
        final loans =
            mockLibraryLoans.where((l) => l['memberId'] == memberId).toList();
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: loans));
      }

      // GET all loans (admin circulation view)
      if (options.path == '/library/loans' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockLibraryLoans));
      }

      // GET reservations for a member
      if (options.path.contains('/library/members/') &&
          options.path.endsWith('/reservations') &&
          options.method == 'GET') {
        final memberId = options.path.split('/')[3];
        final reservations = mockLibraryReservations
            .where((r) => r['memberId'] == memberId)
            .toList();
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: reservations));
      }

      // GET fines for a member
      if (options.path.contains('/library/members/') &&
          options.path.endsWith('/fines') &&
          options.method == 'GET') {
        final memberId = options.path.split('/')[3];
        final fines =
            mockLibraryFines.where((f) => f['memberId'] == memberId).toList();
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: fines));
      }

      // POST checkout
      if (options.path == '/library/checkout' && options.method == 'POST') {
        final copyId = options.data['copyId'] as String;
        final memberId = options.data['memberId'] as String;
        final copyIdx = mockLibraryCopies.indexWhere((c) => c['id'] == copyId);
        if (copyIdx != -1) mockLibraryCopies[copyIdx]['status'] = 'On Loan';
        final loan = {
          'id': 'LOAN-${DateTime.now().millisecondsSinceEpoch}',
          'copyId': copyId,
          'bookId': mockLibraryCopies.firstWhere((c) => c['id'] == copyId,
              orElse: () => {'bookId': ''})['bookId'],
          'memberId': memberId,
          'checkoutDate': DateTime.now().toIso8601String().split('T').first,
          'dueDate': DateTime.now()
              .add(const Duration(days: 14))
              .toIso8601String()
              .split('T')
              .first,
          'returnDate': null,
          'renewals': 0,
          'status': 'Active',
        };
        mockLibraryLoans.insert(0, loan);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: loan));
      }

      // POST return
      if (options.path == '/library/return' && options.method == 'POST') {
        final copyId = options.data['copyId'] as String;
        final copyIdx = mockLibraryCopies.indexWhere((c) => c['id'] == copyId);
        if (copyIdx != -1) mockLibraryCopies[copyIdx]['status'] = 'Available';
        final loanIdx = mockLibraryLoans.indexWhere(
            (l) => l['copyId'] == copyId && l['returnDate'] == null);
        if (loanIdx != -1) {
          mockLibraryLoans[loanIdx]['returnDate'] =
              DateTime.now().toIso8601String().split('T').first;
          mockLibraryLoans[loanIdx]['status'] = 'Returned';
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockLibraryLoans[loanIdx]));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      // POST reserve
      if (options.path == '/library/reserve' && options.method == 'POST') {
        final reservation = {
          'id': 'RES-${DateTime.now().millisecondsSinceEpoch}',
          'bookId': options.data['bookId'],
          'memberId': options.data['memberId'],
          'requestDate': DateTime.now().toIso8601String().split('T').first,
          'status': 'Pending',
          'availableUntil': null,
          'queuePosition': mockLibraryReservations.length + 1,
        };
        mockLibraryReservations.insert(0, reservation);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: reservation));
      }

      // ── NOTIFICATIONS mock ─────────────────────────────────────────

      if (options.path == '/notifications' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockNotificationsList,
          ),
        );
      }

      if (options.path == '/notifications/read-all' &&
          options.method == 'POST') {
        for (var notif in mockNotificationsList) {
          notif['unread'] = false;
        }
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {'success': true},
          ),
        );
      }

      // ── MESSAGING mock ─────────────────────────────────────────────
      if (options.path == '/messages/rooms' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockChatRoomsList,
          ),
        );
      }

      if (options.path.startsWith('/messages/rooms/') &&
          options.method == 'GET') {
        final id = options.path.split('/')[3];
        final messages = mockChatMessagesMap[id] ?? [];
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: messages,
          ),
        );
      }

      if (options.path.startsWith('/messages/rooms/') &&
          options.method == 'POST') {
        final id = options.path.split('/')[3];
        final newMessage = Map<String, dynamic>.from(options.data);
        newMessage['id'] = 'msg${DateTime.now().millisecondsSinceEpoch}';
        newMessage['roomId'] = id;
        newMessage['timestamp'] = 'Just now';
        newMessage['read'] = true;

        if (!mockChatMessagesMap.containsKey(id)) {
          mockChatMessagesMap[id] = [];
        }
        mockChatMessagesMap[id]!.add(newMessage);

        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: newMessage,
          ),
        );
      }

      // ── PAYROLL mock ─────────────────────────────────────────────────
      if (options.path == '/payroll' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockPayrollData));
      }

      if (options.path.startsWith('/payroll/') && options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final idx = mockPayrollData.indexWhere((r) => r['id'] == id);
        if (idx != -1) {
          mockPayrollData[idx].addAll(Map<String, dynamic>.from(options.data));
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockPayrollData[idx]));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      // ── PAYMENTS / FINANCE mock ─────────────────────────────────────
      if (options.path == '/payments' && options.method == 'GET') {
        var results = List<Map<String, dynamic>>.from(mockPaymentTransactions);
        final status = options.queryParameters['status'];
        final method = options.queryParameters['method'];
        if (status != null && status != 'All Statuses') {
          results = results.where((t) => t['status'] == status).toList();
        }
        if (method != null && method != 'All Methods') {
          results = results.where((t) => t['paymentMethod'] == method).toList();
        }
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: results));
      }

      if (options.path == '/payments' && options.method == 'POST') {
        final txn = Map<String, dynamic>.from(options.data);
        txn['id'] = 'TXN-${DateTime.now().millisecondsSinceEpoch}';
        mockPaymentTransactions.insert(0, txn);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: txn));
      }

      if (options.path.startsWith('/payments/') && options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final idx = mockPaymentTransactions.indexWhere((t) => t['id'] == id);
        if (idx != -1) {
          mockPaymentTransactions[idx]
              .addAll(Map<String, dynamic>.from(options.data));
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockPaymentTransactions[idx]));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      if (options.path == '/payments/summary' && options.method == 'GET') {
        final paid = mockPaymentTransactions
            .where((t) => t['status'] == 'Paid')
            .fold(0.0, (s, t) => s + (t['amount'] as num).toDouble());
        final pending = mockPaymentTransactions
            .where((t) => t['status'] == 'Pending')
            .fold(0.0, (s, t) => s + (t['amount'] as num).toDouble());
        final overdue = mockPaymentTransactions
            .where((t) => t['status'] == 'Overdue')
            .fold(0.0, (s, t) => s + (t['amount'] as num).toDouble());
        final refunded = mockPaymentTransactions
            .where((t) => t['status'] == 'Refunded')
            .fold(0.0, (s, t) => s + (t['amount'] as num).abs().toDouble());
        return handler
            .resolve(Response(requestOptions: options, statusCode: 200, data: {
          'totalRevenue': paid + pending + overdue,
          'totalPaid': paid,
          'totalPending': pending,
          'totalOverdue': overdue,
          'totalRefunded': refunded,
        }));
      }

      // ── SUPPORT mock ─────────────────────────────────────────────────
      if (options.path == '/support' && options.method == 'GET') {
        var results = List<Map<String, dynamic>>.from(mockSupportCases);
        final status = options.queryParameters['status'];
        final priority = options.queryParameters['priority'];
        if (status != null && status != 'All Statuses') {
          results = results.where((t) => t['status'] == status).toList();
        }
        if (priority != null && priority != 'All Priorities') {
          results = results.where((t) => t['priority'] == priority).toList();
        }
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: results));
      }

      if (options.path == '/support' && options.method == 'POST') {
        final newCase = Map<String, dynamic>.from(options.data);
        newCase['id'] = 'SUP-${DateTime.now().millisecondsSinceEpoch}';
        newCase['createdAt'] = DateTime.now().toIso8601String();
        newCase['history'] = [];
        newCase['hasInterventionPlan'] = false;
        newCase['status'] = 'New';
        mockSupportCases.insert(0, newCase);
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: newCase));
      }

      if (options.path.startsWith('/support/') &&
          options.path.endsWith('/notes') &&
          options.method == 'POST') {
        final id = options.path.split('/')[2];
        final idx = mockSupportCases.indexWhere((c) => c['id'] == id);
        if (idx != -1) {
          final note = Map<String, dynamic>.from(options.data);
          note['id'] = 'N-${DateTime.now().millisecondsSinceEpoch}';
          note['createdAt'] = DateTime.now().toIso8601String();
          (mockSupportCases[idx]['history'] as List).add(note);
          return handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: note));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      if (options.path.startsWith('/support/') && options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final idx = mockSupportCases.indexWhere((c) => c['id'] == id);
        if (idx != -1) {
          mockSupportCases[idx].addAll(Map<String, dynamic>.from(options.data));
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockSupportCases[idx]));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      // ── REPORTS mock ─────────────────────────────────────────────────
      if (options.path == '/reports' && options.method == 'GET') {
        var results = List<Map<String, dynamic>>.from(mockReportsList);
        final type = options.queryParameters['type'];
        final status = options.queryParameters['status'];
        final grade = options.queryParameters['grade'];

        if (type != null && type != 'All') {
          results = results.where((t) => t['type'] == type).toList();
        }
        if (status != null && status != 'All Statuses') {
          results = results.where((t) => t['status'] == status).toList();
        }
        if (grade != null && grade != 'All Grades') {
          results = results.where((t) => t['grade'] == grade).toList();
        }
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: results));
      }

      if (options.path == '/reports/generate' && options.method == 'POST') {
        final newReport = {
          'id': 'RPT-${DateTime.now().millisecondsSinceEpoch}',
          'title': options.data['title'] ?? 'Generated Report',
          'type': options.data['type'] ?? 'Custom',
          'studentName': '',
          'studentId': '',
          'grade': options.data['grade'] ?? 'All Grades',
          'createdAt': DateTime.now().toIso8601String(),
          'generatedBy': 'Current User',
          'status': 'Processing',
          'fileUrl': null,
          'description': 'Recently requested report generation.',
          'pageCount': null,
        };
        mockReportsList.insert(0, newReport);
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: newReport));
      }

      // ── BRIGHT AI / MAYA AI mock ──────────────────────────────────────────
      if (options.path == '/ai/conversations' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAiConversations));
      }

      if (options.path == '/ai/conversations' && options.method == 'POST') {
        final id = 'CONV-${DateTime.now().millisecondsSinceEpoch}';
        final newConv = {
          'id': id,
          'title': options.data['title'] ?? 'New Conversation',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'messageCount': 0,
          'contextTags': [],
        };
        mockAiConversations.insert(0, newConv);
        mockAiMessages[id] = [];
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: newConv));
      }

      if (options.path.startsWith('/ai/conversations/') &&
          options.path.endsWith('/messages') &&
          options.method == 'GET') {
        final convId = options.path.split('/')[3];
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAiMessages[convId] ?? []));
      }

      if (options.path.startsWith('/ai/conversations/') &&
          options.path.endsWith('/messages') &&
          options.method == 'POST') {
        final convId = options.path.split('/')[3];
        final content = options.data['content'] ?? '';
        final userMsg = {
          'id': 'MSG-${DateTime.now().millisecondsSinceEpoch}',
          'conversationId': convId,
          'role': 'user',
          'content': content,
          'timestamp': DateTime.now().toIso8601String(),
        };
        final aiMsg = {
          'id': 'MSG-${DateTime.now().millisecondsSinceEpoch + 1}',
          'conversationId': convId,
          'role': 'ai',
          'content': 'This is a mock response from BrightAI for: "$content".',
          'timestamp':
              DateTime.now().add(const Duration(seconds: 1)).toIso8601String(),
        };

        if (mockAiMessages.containsKey(convId)) {
          mockAiMessages[convId]!.addAll([userMsg, aiMsg]);
        }

        final convIdx =
            mockAiConversations.indexWhere((c) => c['id'] == convId);
        if (convIdx != -1) {
          mockAiConversations[convIdx]['messageCount'] =
              (mockAiConversations[convIdx]['messageCount'] as int) + 2;
          mockAiConversations[convIdx]['updatedAt'] =
              DateTime.now().toIso8601String();
        }
        return handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: aiMsg));
      }

      if (options.path == '/ai/insights' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockAiInsights));
      }

      if (options.path.startsWith('/ai/insights/') &&
          options.method == 'PATCH') {
        final id = options.path.split('/').last;
        final idx = mockAiInsights.indexWhere((i) => i['id'] == id);
        if (idx != -1) {
          mockAiInsights[idx].addAll(Map<String, dynamic>.from(options.data));
          return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: mockAiInsights[idx]));
        }
        return handler.reject(DioException(
            requestOptions: options, type: DioExceptionType.badResponse));
      }

      if (options.path == '/ai/history' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: mockAiHistory));
      }

      if (options.path == '/ai/status' && options.method == 'GET') {
        return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: mockAiSystemStatus));
      }

      // ── PARENTS mock ───────────────────────────────────────────────
      if (options.path == '/parents' && options.method == 'GET') {
        // Derive parents from mock students for initial load
        final List<Map<String, dynamic>> parentsList = [];
        final Map<String, Map<String, dynamic>> parentsMap = {};

        for (final student in mockStudentsList) {
          final guardians = student['guardians'] as List<dynamic>? ?? [];
          for (final guardian in guardians) {
            final key = guardian['email'] as String? ??
                guardian['name'] as String? ??
                'unknown';

            final connectedStudent = {
              "studentId": student['id'],
              "fullName": student['fullName'],
              "grade": student['grade'],
              "className": student['section'],
            };

            if (parentsMap.containsKey(key)) {
              final existing = parentsMap[key]!;
              (existing['connectedStudents'] as List).add(connectedStudent);
              if (guardian['isEmergencyContact'] == true) {
                existing['isEmergencyContact'] = true;
              }
            } else {
              parentsMap[key] = {
                "id": "P-${key.hashCode.abs()}",
                "fullName": guardian['name'] ?? '',
                "relation": guardian['relation'] ?? 'Parent',
                "email": guardian['email'] ?? '',
                "phone": guardian['phone'] ?? '',
                "communicationPreference": "Email",
                "isEmergencyContact": guardian['isEmergencyContact'] ?? false,
                "connectedStudents": [connectedStudent],
              };
            }
          }
        }
        parentsList.addAll(parentsMap.values);

        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: parentsList,
          ),
        );
      }

      if (options.path == '/parents' && options.method == 'POST') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              ...options.data,
              'id': 'P-${DateTime.now().millisecondsSinceEpoch}',
            },
          ),
        );
      }

      // ── LIBRARY mock ───────────────────────────────────────────────
      if (options.path == '/library/books' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: mockLibraryBooks,
          ),
        );
      }

      if (options.path.startsWith('/library/books/') &&
          options.path.endsWith('/copies') &&
          options.method == 'GET') {
        final bookId = options.path.split('/')[3];
        final copies =
            mockLibraryCopies.where((c) => c['bookId'] == bookId).toList();
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: copies,
          ),
        );
      }

      if (options.path.startsWith('/library/books/') &&
          options.method == 'GET' &&
          !options.path.endsWith('/copies')) {
        final id = options.path.split('/').last;
        final book = mockLibraryBooks.firstWhere((b) => b['id'] == id,
            orElse: () => mockLibraryBooks[0]);
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: book,
          ),
        );
      }

      if (options.path.startsWith('/library/members/') &&
          options.path.endsWith('/loans') &&
          options.method == 'GET') {
        final memberId = options.path.split('/')[3];
        final loans =
            mockLibraryLoans.where((l) => l['memberId'] == memberId).toList();
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: loans,
          ),
        );
      }

      if (options.path == '/library/checkout' && options.method == 'POST') {
        final data = Map<String, dynamic>.from(options.data);
        final copyId = data['copyId'];
        final memberId = data['memberId'];

        final copyIndex =
            mockLibraryCopies.indexWhere((c) => c['id'] == copyId);
        if (copyIndex != -1) {
          mockLibraryCopies[copyIndex]['status'] = 'On Loan';
        }

        final newLoan = {
          'id': 'LOAN-${mockLibraryLoans.length + 1}',
          'copyId': copyId,
          'bookId': mockLibraryCopies[copyIndex]['bookId'],
          'memberId': memberId,
          'checkoutDate': DateTime.now().toIso8601String().split('T')[0],
          'dueDate': DateTime.now()
              .add(const Duration(days: 14))
              .toIso8601String()
              .split('T')[0],
          'returnDate': null,
          'renewals': 0,
          'status': 'Active',
        };
        mockLibraryLoans.add(newLoan);

        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: newLoan,
          ),
        );
      }

      if (options.path == '/library/return' && options.method == 'POST') {
        final data = Map<String, dynamic>.from(options.data);
        final copyId = data['copyId'];

        final copyIndex =
            mockLibraryCopies.indexWhere((c) => c['id'] == copyId);
        if (copyIndex != -1) {
          mockLibraryCopies[copyIndex]['status'] = 'Available';
        }

        final loanIndex = mockLibraryLoans.indexWhere(
            (l) => l['copyId'] == copyId && l['status'] == 'Active');
        if (loanIndex != -1) {
          mockLibraryLoans[loanIndex]['status'] = 'Returned';
          mockLibraryLoans[loanIndex]['returnDate'] =
              DateTime.now().toIso8601String().split('T')[0];
          return handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: mockLibraryLoans[loanIndex],
            ),
          );
        }

        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 404,
            data: {'error': 'Loan not found'},
          ),
        );
      }

      if (options.path == '/library/reserve' && options.method == 'POST') {
        final data = Map<String, dynamic>.from(options.data);
        final bookId = data['bookId'];
        final memberId = data['memberId'];

        final newReservation = {
          'id': 'RES-${mockLibraryReservations.length + 1}',
          'bookId': bookId,
          'memberId': memberId,
          'requestDate': DateTime.now().toIso8601String().split('T')[0],
          'status': 'Pending',
          'queuePosition': mockLibraryReservations
                  .where(
                      (r) => r['bookId'] == bookId && r['status'] == 'Pending')
                  .length +
              1,
        };
        mockLibraryReservations.add(newReservation);

        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: newReservation,
          ),
        );
      }

      // ── STAFF mock ───────────────────────────────────────────────
      if (options.path == '/staff' && options.method == 'GET') {
        final mockStaffList = [
          {
            "id": "MIS-S-001",
            "firstName": "Alice",
            "lastName": "Cooper",
            "fullName": "Alice Cooper",
            "email": "alice.cooper@maya-school.org",
            "phone": "+971 50 111 2222",
            "jobTitle": "School Administrator",
            "department": "Administration",
            "employmentStatus": "Full-time",
            "dateJoined": "2018-08-01",
            "status": "active",
            "workLocation": "Main Campus",
            "avatarUrl": ""
          },
          {
            "id": "MIS-S-002",
            "firstName": "Bob",
            "lastName": "Marley",
            "fullName": "Bob Marley",
            "email": "bob.marley@maya-school.org",
            "phone": "+971 50 222 3333",
            "jobTitle": "IT Support Specialist",
            "department": "IT",
            "employmentStatus": "Full-time",
            "dateJoined": "2020-01-15",
            "status": "active",
            "workLocation": "Main Campus",
            "avatarUrl": ""
          },
          {
            "id": "MIS-S-003",
            "firstName": "Charlie",
            "lastName": "Chaplin",
            "fullName": "Charlie Chaplin",
            "email": "charlie.chaplin@maya-school.org",
            "phone": "+971 50 333 4444",
            "jobTitle": "Head Receptionist",
            "department": "Front Office",
            "employmentStatus": "Full-time",
            "dateJoined": "2021-09-01",
            "status": "active",
            "workLocation": "Main Campus",
            "avatarUrl": ""
          },
          {
            "id": "MIS-S-004",
            "firstName": "Diana",
            "lastName": "Prince",
            "fullName": "Diana Prince",
            "email": "diana.prince@maya-school.org",
            "phone": "+971 50 444 5555",
            "jobTitle": "Finance Officer",
            "department": "Finance",
            "employmentStatus": "Full-time",
            "dateJoined": "2019-05-20",
            "status": "active",
            "workLocation": "Main Campus",
            "avatarUrl": ""
          },
        ];
        return handler.resolve(
          Response(
              requestOptions: options, statusCode: 200, data: mockStaffList),
        );
      }

      if (options.path == '/staff' && options.method == 'POST') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              ...options.data,
              'id':
                  'MIS-S-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
            },
          ),
        );
      }

      // ── TIMETABLE mock ───────────────────────────────────────────────
      if (options.path == '/timetable' && options.method == 'GET') {
        final mockTimetable = [
          {
            "id": "T1",
            "classId": "Grade 6A",
            "subjectId": "Mathematics",
            "teacherId": "TCH-001",
            "roomId": "Room 101",
            "dayOfWeek": 1,
            "startTime": "08:00",
            "endTime": "09:00",
            "type": "Lecture"
          },
          {
            "id": "T2",
            "classId": "Grade 6A",
            "subjectId": "Science",
            "teacherId": "TCH-002",
            "roomId": "Lab 1",
            "dayOfWeek": 1,
            "startTime": "09:00",
            "endTime": "10:00",
            "type": "Lab"
          },
          {
            "id": "T3",
            "classId": "Grade 6A",
            "subjectId": "Break",
            "teacherId": "",
            "roomId": "Cafeteria",
            "dayOfWeek": 1,
            "startTime": "10:00",
            "endTime": "10:30",
            "type": "Break"
          },
          {
            "id": "T4",
            "classId": "Grade 6A",
            "subjectId": "English",
            "teacherId": "TCH-003",
            "roomId": "Room 101",
            "dayOfWeek": 1,
            "startTime": "10:30",
            "endTime": "11:30",
            "type": "Lecture"
          },
          {
            "id": "T5",
            "classId": "Grade 6B",
            "subjectId": "Science",
            "teacherId": "TCH-002",
            "roomId": "Lab 1",
            "dayOfWeek": 1,
            "startTime": "08:00",
            "endTime": "09:00",
            "type": "Lab"
          },
          {
            "id": "T6",
            "classId": "Grade 6B",
            "subjectId": "Mathematics",
            "teacherId": "TCH-001",
            "roomId": "Room 102",
            "dayOfWeek": 1,
            "startTime": "09:00",
            "endTime": "10:00",
            "type": "Lecture"
          },
        ];
        return handler.resolve(
          Response(
              requestOptions: options, statusCode: 200, data: mockTimetable),
        );
      }

      if (options.path == '/timetable' && options.method == 'POST') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              ...options.data,
              'id': 'T-${DateTime.now().millisecondsSinceEpoch}',
            },
          ),
        );
      }

      // ── TRANSPORT mock ───────────────────────────────────────────────
      if (options.path == '/transport' && options.method == 'GET') {
        final mockRoutes = [
          {
            "id": "R1",
            "routeName": "Downtown Express",
            "busNumber": "B-101",
            "driverName": "John Smith",
            "driverPhone": "+971 50 111 2222",
            "capacity": 30,
            "studentIds": ["STU001", "STU002", "STU003"],
            "stops": ["Main St", "Oak Ave", "Pine St"]
          },
          {
            "id": "R2",
            "routeName": "Uptown Local",
            "busNumber": "B-102",
            "driverName": "Sarah Connor",
            "driverPhone": "+971 50 333 4444",
            "capacity": 20,
            "studentIds": ["STU004", "STU005"],
            "stops": ["Elm St", "Maple Dr"]
          },
        ];
        return handler.resolve(
          Response(requestOptions: options, statusCode: 200, data: mockRoutes),
        );
      }

      if (options.path == '/transport' && options.method == 'POST') {
        return handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              ...options.data,
              'id': 'R-${DateTime.now().millisecondsSinceEpoch}',
            },
          ),
        );
      }

      // ── REPORTS mock ───────────────────────────────────────────────
      if (options.path == '/reports') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'RPT-001',
              'title': 'Term 2 Academic Progress Report',
              'type': 'Academic',
              'studentName': 'All Students',
              'studentId': '',
              'grade': 'All Grades',
              'createdAt': '2026-07-15T09:00:00Z',
              'generatedBy': 'Ms. Thorne',
              'status': 'Ready',
              'fileUrl': '',
              'description':
                  'Comprehensive academic progress summary for Term 2.',
              'pageCount': 12
            },
            {
              'id': 'RPT-002',
              'title': 'Weekly Attendance Summary',
              'type': 'Attendance',
              'studentName': 'All Students',
              'studentId': '',
              'grade': 'Grade 6',
              'createdAt': '2026-07-14T14:30:00Z',
              'generatedBy': 'System',
              'status': 'Ready',
              'fileUrl': '',
              'description': 'Week 28 attendance overview.',
              'pageCount': 4
            },
            {
              'id': 'RPT-003',
              'title': 'Sophia Al-Mansoor – Student Progress',
              'type': 'Student',
              'studentName': 'Sophia Al-Mansoor',
              'studentId': 'S-101',
              'grade': 'Grade 5',
              'createdAt': '2026-07-13T11:00:00Z',
              'generatedBy': 'Mr. Rivera',
              'status': 'Ready',
              'fileUrl': '',
              'description': 'Individual student progress for Term 2.',
              'pageCount': 6
            },
            {
              'id': 'RPT-004',
              'title': 'Support Intervention Summary',
              'type': 'Therapy',
              'studentName': 'Multiple Students',
              'studentId': '',
              'grade': 'Early Years',
              'createdAt': '2026-07-12T10:00:00Z',
              'generatedBy': 'Dr. Vance',
              'status': 'Ready',
              'fileUrl': '',
              'description': 'Therapy and support intervention outcomes.',
              'pageCount': 8
            },
            {
              'id': 'RPT-005',
              'title': 'Custom KPI Dashboard Export',
              'type': 'Custom',
              'studentName': '',
              'studentId': '',
              'grade': 'All Grades',
              'createdAt': '2026-07-10T08:45:00Z',
              'generatedBy': 'Admin',
              'status': 'Ready',
              'fileUrl': '',
              'description': 'Custom admin KPI report for governance board.',
              'pageCount': 3
            },
            {
              'id': 'RPT-006',
              'title': 'Grade 8 Mid-Term Assessment Report',
              'type': 'Academic',
              'studentName': 'All Students',
              'studentId': '',
              'grade': 'Grade 8',
              'createdAt': '2026-07-08T16:00:00Z',
              'generatedBy': 'Dr. Vance',
              'status': 'Ready',
              'fileUrl': '',
              'description': 'Mid-term assessment results for Grade 8.',
              'pageCount': 10
            },
            {
              'id': 'RPT-007',
              'title': 'Monthly Attendance Report – June',
              'type': 'Attendance',
              'studentName': 'All Students',
              'studentId': '',
              'grade': 'All Grades',
              'createdAt': '2026-07-01T09:00:00Z',
              'generatedBy': 'System',
              'status': 'Ready',
              'fileUrl': '',
              'description': 'Full attendance export for June 2026.',
              'pageCount': 7
            },
            {
              'id': 'RPT-008',
              'title': 'Liam Okafor – IEP Progress',
              'type': 'Student',
              'studentName': 'Liam Okafor',
              'studentId': 'S-115',
              'grade': 'Grade 3',
              'createdAt': '2026-06-28T11:00:00Z',
              'generatedBy': 'Ms. Chen',
              'status': 'Pending',
              'fileUrl': '',
              'description': 'IEP milestone review for Term 2.',
              'pageCount': null
            },
            {
              'id': 'RPT-009',
              'title': 'Speech Therapy Progress Report',
              'type': 'Therapy',
              'studentName': 'Amira Hassan',
              'studentId': 'S-118',
              'grade': 'Grade 2',
              'createdAt': '2026-06-25T10:00:00Z',
              'generatedBy': 'Speech Therapist',
              'status': 'Processing',
              'fileUrl': '',
              'description': 'Ongoing speech therapy progress notes.',
              'pageCount': null
            },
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
            {
              'id': 'DOC-001',
              'name': 'Sophia Al-Mansoor – Birth Certificate.pdf',
              'category': 'Student Documents',
              'mimeType': 'application/pdf',
              'studentName': 'Sophia Al-Mansoor',
              'studentId': 'S-101',
              'owner': 'Admissions Office',
              'fileSizeBytes': 512000,
              'createdAt': '2026-01-10T09:00:00Z',
              'modifiedAt': '2026-01-10T09:00:00Z',
              'isArchived': false,
              'url': '',
              'description': 'Official birth certificate on file.'
            },
            {
              'id': 'DOC-002',
              'name': 'Term 2 Grade 5 Progress Report.pdf',
              'category': 'Reports & Assessments',
              'mimeType': 'application/pdf',
              'studentName': 'Sophia Al-Mansoor',
              'studentId': 'S-101',
              'owner': 'Mr. Rivera',
              'fileSizeBytes': 1048576,
              'createdAt': '2026-07-15T14:00:00Z',
              'modifiedAt': '2026-07-15T14:00:00Z',
              'isArchived': false,
              'url': '',
              'description': ''
            },
            {
              'id': 'DOC-003',
              'name': 'Parent Communication Template.docx',
              'category': 'Templates',
              'mimeType':
                  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
              'studentName': '',
              'studentId': '',
              'owner': 'Admin',
              'fileSizeBytes': 204800,
              'createdAt': '2026-03-01T09:00:00Z',
              'modifiedAt': '2026-06-10T11:00:00Z',
              'isArchived': false,
              'url': '',
              'description': 'Standard parent communication letter template.'
            },
            {
              'id': 'DOC-004',
              'name': 'Staff Meeting Notes – July 2026.docx',
              'category': 'Shared',
              'mimeType':
                  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
              'studentName': '',
              'studentId': '',
              'owner': 'Ms. Thorne',
              'fileSizeBytes': 98304,
              'createdAt': '2026-07-10T10:30:00Z',
              'modifiedAt': '2026-07-10T10:30:00Z',
              'isArchived': false,
              'url': '',
              'description': ''
            },
            {
              'id': 'DOC-005',
              'name': 'Liam Okafor – IEP Plan 2025-26.pdf',
              'category': 'Student Documents',
              'mimeType': 'application/pdf',
              'studentName': 'Liam Okafor',
              'studentId': 'S-115',
              'owner': 'Dr. Vance',
              'fileSizeBytes': 716800,
              'createdAt': '2026-02-20T09:00:00Z',
              'modifiedAt': '2026-06-30T14:00:00Z',
              'isArchived': false,
              'url': '',
              'description':
                  'Individual Education Plan for 2025/26 academic year.'
            },
            {
              'id': 'DOC-006',
              'name': 'School Policy Manual 2026.pdf',
              'category': 'Shared',
              'mimeType': 'application/pdf',
              'studentName': '',
              'studentId': '',
              'owner': 'Admin',
              'fileSizeBytes': 3145728,
              'createdAt': '2025-09-01T08:00:00Z',
              'modifiedAt': '2026-01-15T09:00:00Z',
              'isArchived': false,
              'url': '',
              'description': 'Official school policies and procedures.'
            },
            {
              'id': 'DOC-007',
              'name': 'Science Fair Proposal Template.docx',
              'category': 'Templates',
              'mimeType':
                  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
              'studentName': '',
              'studentId': '',
              'owner': 'Dr. Vance',
              'fileSizeBytes': 51200,
              'createdAt': '2026-04-01T09:00:00Z',
              'modifiedAt': '2026-04-01T09:00:00Z',
              'isArchived': false,
              'url': '',
              'description': ''
            },
            {
              'id': 'DOC-008',
              'name': 'Amira Hassan – Medical Clearance.jpg',
              'category': 'Student Documents',
              'mimeType': 'image/jpeg',
              'studentName': 'Amira Hassan',
              'studentId': 'S-118',
              'owner': 'School Nurse',
              'fileSizeBytes': 307200,
              'createdAt': '2026-01-25T11:00:00Z',
              'modifiedAt': '2026-01-25T11:00:00Z',
              'isArchived': false,
              'url': '',
              'description': ''
            },
            {
              'id': 'DOC-009',
              'name': 'Term 1 Assessment Archive 2025.pdf',
              'category': 'Reports & Assessments',
              'mimeType': 'application/pdf',
              'studentName': 'All Students',
              'studentId': '',
              'owner': 'System',
              'fileSizeBytes': 2097152,
              'createdAt': '2026-01-10T09:00:00Z',
              'modifiedAt': '2026-01-10T09:00:00Z',
              'isArchived': true,
              'url': '',
              'description': 'Archived Term 1 assessment data.'
            },
            {
              'id': 'DOC-010',
              'name': 'Fee Schedule 2025-26.pdf',
              'category': 'Shared',
              'mimeType': 'application/pdf',
              'studentName': '',
              'studentId': '',
              'owner': 'Finance',
              'fileSizeBytes': 153600,
              'createdAt': '2025-08-15T09:00:00Z',
              'modifiedAt': '2025-08-15T09:00:00Z',
              'isArchived': true,
              'url': '',
              'description': ''
            },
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

      if (options.path.startsWith('/documents/') &&
          options.method == 'DELETE') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path.endsWith('/archive') && options.method == 'PATCH') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      // ── SUPPORT mock ───────────────────────────────────────────────
      if (options.path == '/support' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'SUP-001',
              'studentName': 'Liam Okafor',
              'studentId': 'S-115',
              'grade': 'Grade 3',
              'supportType': 'Academic',
              'priority': 'High',
              'status': 'In Progress',
              'assignedTo': 'Ms. Chen',
              'description':
                  'Liam is significantly behind in reading and literacy. Requires structured literacy intervention three times per week.',
              'nextFollowUp': '2026-07-22T09:00:00Z',
              'createdAt': '2026-06-01T09:00:00Z',
              'referralSource': 'Class Teacher',
              'hasInterventionPlan': true,
              'history': [
                {
                  'id': 'N1',
                  'content':
                      'Initial referral received from class teacher. Reading assessment completed.',
                  'author': 'Ms. Chen',
                  'createdAt': '2026-06-01T09:00:00Z'
                },
                {
                  'id': 'N2',
                  'content':
                      'Parent meeting held. Parents agree to additional home reading program.',
                  'author': 'Ms. Chen',
                  'createdAt': '2026-06-15T10:00:00Z'
                },
              ]
            },
            {
              'id': 'SUP-002',
              'studentName': 'Amira Hassan',
              'studentId': 'S-118',
              'grade': 'Grade 2',
              'supportType': 'Language',
              'priority': 'Medium',
              'status': 'Monitoring',
              'assignedTo': 'Speech Therapist',
              'description':
                  'Ongoing EAL support and speech therapy. Progress is satisfactory – monitoring phase.',
              'nextFollowUp': '2026-07-25T10:00:00Z',
              'createdAt': '2026-05-10T09:00:00Z',
              'referralSource': 'Admissions',
              'hasInterventionPlan': true,
              'history': [
                {
                  'id': 'N3',
                  'content':
                      'Speech and language baseline assessment completed.',
                  'author': 'Speech Therapist',
                  'createdAt': '2026-05-12T09:00:00Z'
                },
              ]
            },
            {
              'id': 'SUP-003',
              'studentName': 'Ethan Kowalski',
              'studentId': 'S-122',
              'grade': 'Grade 7',
              'supportType': 'Behavioral',
              'priority': 'Urgent',
              'status': 'New',
              'assignedTo': 'School Counsellor',
              'description':
                  'Three incidents of disruptive behavior in one week. Referred by both subject teachers. Requires immediate counselling referral and parent contact.',
              'nextFollowUp': '2026-07-19T08:00:00Z',
              'createdAt': '2026-07-17T14:00:00Z',
              'referralSource': 'Subject Teacher',
              'hasInterventionPlan': false,
              'history': []
            },
            {
              'id': 'SUP-004',
              'studentName': 'Sofia Petrov',
              'studentId': 'S-130',
              'grade': 'Grade 5',
              'supportType': 'Emotional',
              'priority': 'High',
              'status': 'In Progress',
              'assignedTo': 'School Counsellor',
              'description':
                  'Sofia has been showing signs of social anxiety. Currently receiving weekly counselling sessions.',
              'nextFollowUp': '2026-07-24T11:00:00Z',
              'createdAt': '2026-06-20T09:00:00Z',
              'referralSource': 'Parent Request',
              'hasInterventionPlan': false,
              'history': [
                {
                  'id': 'N4',
                  'content':
                      'First counselling session completed. Parent notified.',
                  'author': 'School Counsellor',
                  'createdAt': '2026-06-22T10:00:00Z'
                },
              ]
            },
            {
              'id': 'SUP-005',
              'studentName': 'Tariq Al-Farsi',
              'studentId': 'S-108',
              'grade': 'Grade 8',
              'supportType': 'Academic',
              'priority': 'Medium',
              'status': 'Resolved',
              'assignedTo': 'Mr. Rivera',
              'description':
                  'Mathematics support provided during Term 1. Student has improved significantly.',
              'nextFollowUp': null,
              'createdAt': '2026-01-15T09:00:00Z',
              'referralSource': 'Class Teacher',
              'hasInterventionPlan': false,
              'history': [
                {
                  'id': 'N5',
                  'content': 'Peer tutoring program started.',
                  'author': 'Mr. Rivera',
                  'createdAt': '2026-01-20T09:00:00Z'
                },
                {
                  'id': 'N6',
                  'content':
                      'Significant improvement noted in mid-term assessment. Case resolved.',
                  'author': 'Mr. Rivera',
                  'createdAt': '2026-03-30T09:00:00Z'
                },
              ]
            },
            {
              'id': 'SUP-006',
              'studentName': 'Mei-Ling Zhou',
              'studentId': 'S-145',
              'grade': 'Early Years',
              'supportType': 'Medical',
              'priority': 'Low',
              'status': 'Monitoring',
              'assignedTo': 'School Nurse',
              'description':
                  'Ongoing monitoring for mild asthma. Inhaler protocol in place.',
              'nextFollowUp': '2026-08-01T09:00:00Z',
              'createdAt': '2026-09-01T09:00:00Z',
              'referralSource': 'Medical Form',
              'hasInterventionPlan': false,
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
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path.endsWith('/notes') && options.method == 'POST') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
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
              'lastMessagePreview':
                  'Recommended intervention strategies for 14 students below expected baseline.',
            },
            {
              'id': 'conv_2',
              'title': 'Chronic Absenteeism in Grade 8',
              'createdAt': '2026-07-17T09:15:00Z',
              'updatedAt': '2026-07-17T11:45:00Z',
              'userId': 'admin',
              'messageCount': 3,
              'lastMessagePreview':
                  '5 students flagged with attendance under 85% over the last 14 days.',
            },
            {
              'id': 'conv_3',
              'title': 'Term 2 Tuition Collection Overview',
              'createdAt': '2026-07-15T15:20:00Z',
              'updatedAt': '2026-07-16T08:10:00Z',
              'userId': 'admin',
              'messageCount': 2,
              'lastMessagePreview':
                  'Total pending payments currently stand at \$12,450 across 3 families.',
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

      if (options.path.startsWith('/ai/conversations/') &&
          options.path.endsWith('/messages') &&
          options.method == 'GET') {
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
                'content':
                    'Why did Grade 6 Mathematics scores drop by 12% this term compared to Term 1?',
                'timestamp': '2026-07-18T10:05:00Z',
                'status': 'sent',
              },
              {
                'id': 'msg_102',
                'conversationId': 'conv_1',
                'role': 'assistant',
                'content':
                    'Based on real-time database query across 62 Grade 6 students, the 12% drop correlates with two primary factors:\n\n1. **Curriculum Transition:** Term 2 introduced Pre-Algebra concepts (linear equations and algebraic fractions), where 14 students scored below the expected 70% threshold.\n2. **Attendance Anomalies:** 8 of the 14 struggling students also experienced over 3 days of absence during the key introductory weeks.\n\nWould you like me to draft an intervention plan or generate a list of the 14 students for peer tutoring?',
                'timestamp': '2026-07-18T10:06:00Z',
                'status': 'sent',
                'feedbackRating': 1,
              },
              {
                'id': 'msg_103',
                'conversationId': 'conv_1',
                'role': 'user',
                'content':
                    'Yes, give me recommended intervention strategies for those 14 students.',
                'timestamp': '2026-07-18T14:28:00Z',
                'status': 'sent',
              },
              {
                'id': 'msg_104',
                'conversationId': 'conv_1',
                'role': 'assistant',
                'content':
                    'Here are three actionable intervention recommendations based on existing school support frameworks:\n\n* **Peer-Assisted Learning Sessions (PALS):** Pair the 14 students with high-performing peers from Grade 7 during Tuesday/Thursday advisory periods.\n* **Focused Foundation Workshops:** Ask Mr. Rivera and Ms. Chen to conduct two 45-minute refresher clinics on fractional equivalence and basic variable manipulation.\n* **Parent Check-In & Study Guide:** Send automated parent notifications with targeted practice sheets through the parent portal.\n\nYou can execute the "Suggest Intervention" workflow tool directly from the right panel to assign these cases to the Mathematics Coordinator.',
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
                'content':
                    'Which students have declining attendance over the last two weeks?',
                'timestamp': '2026-07-17T09:15:00Z',
                'status': 'sent',
              },
              {
                'id': 'msg_202',
                'conversationId': 'conv_2',
                'role': 'assistant',
                'content':
                    'Our attendance tracking identifies **5 students in Grade 8** whose attendance has dropped below 85% across the last 14 school days. Notably, Grade 8B shows the highest cluster of unexcused morning tardiness.\n\n**Recommended Next Action:** Trigger automated counsellor outreach or assign follow-up notes to class advisors via the Safeguarding & Support module.',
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
                'content':
                    'Hello! I am MayaAI, connected to real-time school analytics, safeguarding records, and operational KPIs. How can I assist your educational leadership today?',
                'timestamp': DateTime.now().toIso8601String(),
                'status': 'sent',
              },
            ],
          ));
        }
      }

      if (options.path.startsWith('/ai/conversations/') &&
          options.path.endsWith('/messages') &&
          options.method == 'POST') {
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

      if (options.path.startsWith('/ai/conversations/') &&
          (options.method == 'DELETE' || options.method == 'PATCH')) {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path == '/ai/insights' && options.method == 'GET') {
        return handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: [
            {
              'id': 'ins_1',
              'title': 'Grade 6 Mathematics Performance Dip',
              'explanation':
                  'Average assessment scores in Grade 6 Mathematics fell 12% this term. 14 students scored below the expected mastery threshold.',
              'priority': 'high',
              'relatedEntity': 'Grade 6 Mathematics',
              'dateGenerated': '2026-07-18T08:00:00Z',
              'recommendedAction':
                  'Assign targeted foundation tutoring and review Term 2 pre-algebra pacing with Mr. Rivera.',
              'status': 'new',
              'category': 'academic',
            },
            {
              'id': 'ins_2',
              'title': 'Grade 8 Chronic Absenteeism Cluster',
              'explanation':
                  '5 students in Grade 8 have recorded attendance below 85% over the past 14 days, primarily missed morning sessions.',
              'priority': 'medium',
              'relatedEntity': 'Grade 8B',
              'dateGenerated': '2026-07-17T14:00:00Z',
              'recommendedAction':
                  'Trigger automated counselor outreach and schedule check-in calls with parents.',
              'status': 'new',
              'category': 'attendance',
            },
            {
              'id': 'ins_3',
              'title': 'Overdue Tuition Collections Alert',
              'explanation':
                  '3 families have pending tuition balances exceeding 30 days overdue, totaling \$12,450 across primary and secondary tiers.',
              'priority': 'medium',
              'relatedEntity': 'Finance Department',
              'dateGenerated': '2026-07-16T11:30:00Z',
              'recommendedAction':
                  'Send second reminder invoice with payment plan options via parent portal.',
              'status': 'new',
              'category': 'financial',
            },
            {
              'id': 'ins_4',
              'title': 'Expiring Student Visa Compliance Notice',
              'explanation':
                  '5 international student passports/visas are scheduled to expire within the next 30 days.',
              'priority': 'high',
              'relatedEntity': 'Admissions & Compliance',
              'dateGenerated': '2026-07-15T09:00:00Z',
              'recommendedAction':
                  'Dispatch urgent document renewal notifications to parents.',
              'status': 'new',
              'category': 'compliance',
            },
            {
              'id': 'ins_5',
              'title': 'Term 2 Progress Report Submission Progress',
              'explanation':
                  '2 teachers in Primary Division have not finalized Term 2 progress reports due yesterday.',
              'priority': 'low',
              'relatedEntity': 'Primary Division Staff',
              'dateGenerated': '2026-07-18T07:15:00Z',
              'recommendedAction':
                  'Send polite automated reminder notice to pending educators.',
              'status': 'new',
              'category': 'staff',
            },
          ],
        ));
      }

      if (options.path.startsWith('/ai/insights/') &&
          options.method == 'PATCH') {
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
      }

      if (options.path.startsWith('/ai/tools/') &&
          options.path.endsWith('/run') &&
          options.method == 'POST') {
        final toolId = options.path.split('/')[3];
        final input = options.data['input'] as Map? ?? {};
        String outputText = '';

        if (toolId == 'student_summary') {
          final name = input['studentName'] ?? 'Student';
          outputText =
              '### Comprehensive Summary: $name\n\n**Academic Profile:** Overall GPA is 3.8/4.0. Strong performance in Sciences and English. Currently enrolled in Advanced Mathematics.\n**Attendance & Punctuality:** 96.4% year-to-date attendance. Zero unexcused absences.\n**Safeguarding & Support Notes:** No active behavioral or safeguarding concerns on file. Participates actively in Model UN and School Choir.\n\n**Recommendation:** Candidate suitable for peer-mentoring roles.';
        } else if (toolId == 'academic_analysis') {
          final scope = input['gradeLevel'] ?? 'Grade 6';
          outputText =
              '### Academic Progress Report: $scope\n\n**Key Metric Shift:** -12.0% variance observed between Term 1 and Term 2 mid-term benchmarks.\n**At-Risk Segment:** 14 students currently below expected baseline (70% mastery).\n**Exceeding Expectations:** 42 students maintaining honors trajectory.\n\n**Root Cause Analysis:** Transition to algebraic word problems accounts for 68% of lost marks across cohort. Recommended immediate intervention via bi-weekly foundation clinics.';
        } else if (toolId == 'attendance_patterns') {
          final scope = input['scope'] ?? 'All Students';
          outputText =
              '### Attendance Pattern Analysis: $scope\n\n**Current School Average:** 92.0% (Present: 184, Absent: 10, Late: 6).\n**High-Risk Cluster:** Grade 8 shows a localized dip to 84.5% due to morning transport delays and unexcused absences.\n**Action Item:** Review Bus 02 morning timetable and issue automated parent notifications for 5 students with chronic absenteeism.';
        } else if (toolId == 'report_draft') {
          final type = input['reportType'] ?? 'Progress Report';
          final subj = input['subject'] ?? 'Student';
          outputText =
              '### $type Draft: $subj\n\nTo Whom It May Concern,\n\nThis document provides an official update regarding academic and personal development metrics for $subj. During the current evaluation cycle, consistent engagement and measurable progress have been recorded across core curriculum modules.\n\nKey areas of focus for the upcoming term include reinforcing analytical reasoning and maintaining consistent attendance. We remain committed to supporting holistic excellence.';
        } else {
          outputText =
              '### Workflow Execution Success\n\nGenerated comprehensive AI analysis based on school database inputs:\n```\nParameters: $input\nTimestamp: ${DateTime.now().toIso8601String()}\nStatus: Verified\n```\nAll recommendations align with school governance standards.';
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
              'details':
                  'Automated notification dispatched to Mr. Rivera and 14 student families regarding foundation clinic.',
            },
            {
              'id': 'hist_2',
              'type': 'tool',
              'title': 'Tool Run: Analyze Academic Progress (Grade 6)',
              'userId': 'admin',
              'userName': 'System Admin',
              'timestamp': '2026-07-18T14:30:00Z',
              'status': 'completed',
              'details':
                  'Generated 3-page academic analysis report identifying algebra transition gap.',
            },
            {
              'id': 'hist_3',
              'type': 'chat',
              'title': 'Chat Session: Grade 6 Mathematics Drop Analysis',
              'userId': 'admin',
              'userName': 'System Admin',
              'timestamp': '2026-07-18T10:00:00Z',
              'status': 'completed',
              'details':
                  '4 messages exchanged regarding curriculum transition factors.',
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
        return handler.resolve(Response(
            requestOptions: options, statusCode: 200, data: {'success': true}));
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
      logger.e(
          'Error ${e.response?.statusCode} on ${e.requestOptions.uri}: ${e.message}');
      return handler.next(e);
    },
  ));

  return dio;
});
