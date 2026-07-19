class MockVisitorData {
  static List<Map<String, dynamic>> get mockVisitors => [
    {
      'id': 'v-1',
      'name': 'John Doe',
      'purpose': 'Meeting with Principal',
      'phone': '555-0100',
      'hostId': 'STF001',
      'hostName': 'Principal Skinner',
      'checkInTime': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      'checkOutTime': null,
      'status': 'Active',
    },
    {
      'id': 'v-2',
      'name': 'Jane Smith',
      'purpose': 'Parent-Teacher Conference',
      'phone': '555-0200',
      'hostId': 'TCH002',
      'hostName': 'Mr. Garrison',
      'checkInTime': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
      'checkOutTime': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      'status': 'CheckedOut',
    },
    {
      'id': 'v-3',
      'name': 'Mike Johnson',
      'purpose': 'IT Maintenance',
      'phone': '555-0300',
      'hostId': 'STF005',
      'hostName': 'IT Dept',
      'checkInTime': DateTime.now().subtract(const Duration(minutes: 30)).toIso8601String(),
      'checkOutTime': null,
      'status': 'Active',
    },
  ];
}
