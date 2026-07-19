class MockExamData {
  static List<Map<String, dynamic>> get mockExams => [
    {
      'id': 'ex-1',
      'title': 'Mid-Term Examinations 2026',
      'termId': 't-1',
      'academicYear': '2026-2027',
      'startDate': DateTime.now().add(const Duration(days: 14)).toIso8601String(),
      'endDate': DateTime.now().add(const Duration(days: 21)).toIso8601String(),
      'status': 'Upcoming',
    },
    {
      'id': 'ex-2',
      'title': 'End of Year Examinations 2025',
      'termId': 't-3',
      'academicYear': '2025-2026',
      'startDate': DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
      'endDate': DateTime.now().subtract(const Duration(days: 50)).toIso8601String(),
      'status': 'Completed',
    },
  ];

  static List<Map<String, dynamic>> get mockSchedules => [
    {
      'id': 'sch-1',
      'examId': 'ex-1',
      'subjectId': 'sub-1',
      'subjectName': 'Mathematics',
      'date': DateTime.now().add(const Duration(days: 14)).toIso8601String(),
      'timeString': '09:00 AM - 11:30 AM',
      'roomId': 'r-101',
      'invigilatorId': 'TCH001',
    },
    {
      'id': 'sch-2',
      'examId': 'ex-1',
      'subjectId': 'sub-2',
      'subjectName': 'Physics',
      'date': DateTime.now().add(const Duration(days: 15)).toIso8601String(),
      'timeString': '01:00 PM - 03:00 PM',
      'roomId': 'r-102',
      'invigilatorId': 'TCH002',
    },
  ];
}
