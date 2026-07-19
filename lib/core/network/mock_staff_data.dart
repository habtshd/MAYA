final List<Map<String, dynamic>> mockDepartmentsList = [
  {
    'id': 'D1',
    'name': 'Science',
    'headOfDepartmentId': 'TCH-001',
    'headOfDepartmentName': 'Dr. White',
    'description': 'Physics, Chemistry, and Biology',
    'employeeCount': 12,
  },
  {
    'id': 'D2',
    'name': 'Mathematics',
    'headOfDepartmentId': 'TCH-002',
    'headOfDepartmentName': 'Mr. Rivera',
    'description': 'Algebra, Geometry, Calculus',
    'employeeCount': 10,
  },
  {
    'id': 'D3',
    'name': 'Humanities',
    'headOfDepartmentId': 'TCH-003',
    'headOfDepartmentName': 'Mrs. Smith',
    'description': 'History, Geography, Sociology',
    'employeeCount': 8,
  },
  {
    'id': 'D4',
    'name': 'Administration',
    'headOfDepartmentId': 'ADM-001',
    'headOfDepartmentName': 'Principal Johnson',
    'description': 'School Operations and HR',
    'employeeCount': 5,
  },
];

final List<Map<String, dynamic>> mockLeaveRequestsList = [
  {
    'id': 'L1',
    'staffId': 'TCH-001',
    'staffName': 'Dr. White',
    'type': 'Sick',
    'startDate': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
    'endDate': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
    'status': 'Pending',
    'reason': 'Flu symptoms',
    'reviewerId': '',
  },
  {
    'id': 'L2',
    'staffId': 'TCH-002',
    'staffName': 'Mr. Rivera',
    'type': 'Vacation',
    'startDate': DateTime.now().add(const Duration(days: 14)).toIso8601String(),
    'endDate': DateTime.now().add(const Duration(days: 21)).toIso8601String(),
    'status': 'Approved',
    'reason': 'Family trip',
    'reviewerId': 'ADM-001',
  },
  {
    'id': 'L3',
    'staffId': 'TCH-003',
    'staffName': 'Mrs. Smith',
    'type': 'Unpaid',
    'startDate': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    'endDate': DateTime.now().subtract(const Duration(days: 4)).toIso8601String(),
    'status': 'Rejected',
    'reason': 'Personal errands',
    'reviewerId': 'ADM-001',
  },
];

final List<Map<String, dynamic>> mockStaffList = List.generate(50, (index) {
  return {
    'id': 'STF-${index.toString().padLeft(3, '0')}',
    'firstName': 'Staff$index',
    'lastName': 'User',
    'fullName': 'Staff$index User',
    'email': 'staff$index@maya.edu',
    'phone': '+1555${1000 + index}',
    'jobTitle': index % 5 == 0 ? 'Administrator' : 'Teacher',
    'department': index % 3 == 0 ? 'Science' : (index % 2 == 0 ? 'Mathematics' : 'Humanities'),
    'employmentStatus': 'Full-Time',
    'dateJoined': DateTime.now().subtract(Duration(days: index * 30)).toIso8601String(),
    'status': 'Active',
    'workLocation': 'Main Campus',
    'avatarUrl': '',
  };
});
