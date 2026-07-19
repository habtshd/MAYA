class MockDisciplineData {
  static List<Map<String, dynamic>> get mockRecords => [
    {
      'id': 'br-1',
      'studentId': 'STU001',
      'type': 'Merit',
      'points': 5,
      'description': 'Helped organize the library shelves.',
      'reportedBy': 'TCH001',
      'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      'status': 'Resolved',
    },
    {
      'id': 'br-2',
      'studentId': 'STU001',
      'type': 'Infraction',
      'points': -2,
      'description': 'Late to class without a pass.',
      'reportedBy': 'TCH002',
      'date': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
      'status': 'Active',
    },
    {
      'id': 'br-3',
      'studentId': 'STU002',
      'type': 'Demerit',
      'points': -5,
      'description': 'Using mobile phone during exam.',
      'reportedBy': 'TCH003',
      'date': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
      'status': 'Active',
    },
  ];
}
