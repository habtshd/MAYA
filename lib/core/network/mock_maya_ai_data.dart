final List<Map<String, dynamic>> mockAiConversations = [
  {
    'id': 'CONV-001',
    'title': 'Student performance analysis',
    'createdAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    'updatedAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    'messageCount': 4,
    'contextTags': ['academic', 'performance'],
  },
  {
    'id': 'CONV-002',
    'title': 'Generate schedule for next term',
    'createdAt': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    'updatedAt': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    'messageCount': 2,
    'contextTags': ['scheduling', 'admin'],
  },
];

final Map<String, List<Map<String, dynamic>>> mockAiMessages = {
  'CONV-001': [
    {
      'id': 'MSG-001',
      'conversationId': 'CONV-001',
      'role': 'user',
      'content': 'Can you analyze the recent math test scores for 10th grade?',
      'timestamp': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    },
    {
      'id': 'MSG-002',
      'conversationId': 'CONV-001',
      'role': 'ai',
      'content': 'Based on the latest assessment, 10th-grade math scores show a bimodal distribution. 40% of students scored above 85%, while 25% scored below 60%. The main area of difficulty appears to be quadratic equations.',
      'timestamp': DateTime.now().subtract(const Duration(days: 2, minutes: -1)).toIso8601String(),
    },
  ],
  'CONV-002': [
    {
      'id': 'MSG-003',
      'conversationId': 'CONV-002',
      'role': 'user',
      'content': 'I need to generate a timetable draft for the Science department.',
      'timestamp': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    },
    {
      'id': 'MSG-004',
      'conversationId': 'CONV-002',
      'role': 'ai',
      'content': 'I have generated a draft timetable for the Science department. It avoids double-booking labs and respects the preferred hours for senior teachers.',
      'timestamp': DateTime.now().subtract(const Duration(days: 5, minutes: -2)).toIso8601String(),
    },
  ],
};

final List<Map<String, dynamic>> mockAiInsights = [
  {
    'id': 'INS-001',
    'title': 'High Absenteeism in 8th Grade',
    'description': 'Attendance for 8th-grade classes has dropped by 15% this week compared to the monthly average.',
    'type': 'Attendance',
    'severity': 'high',
    'confidenceScore': 0.92,
    'generatedAt': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
    'status': 'active',
  },
  {
    'id': 'INS-002',
    'title': 'Library Fine Spike',
    'description': 'Overdue library fines have increased significantly. Consider sending a broadcast reminder.',
    'type': 'Library',
    'severity': 'medium',
    'confidenceScore': 0.85,
    'generatedAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    'status': 'active',
  },
];

final List<Map<String, dynamic>> mockAiHistory = [
  {
    'id': 'HIST-001',
    'action': 'Generated Report',
    'details': 'AI generated custom report for 10th-grade mathematics.',
    'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    'userId': 'admin',
    'status': 'success',
  },
  {
    'id': 'HIST-002',
    'action': 'Schedule Optimization',
    'details': 'AI optimized library staff shift schedules.',
    'timestamp': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
    'userId': 'admin',
    'status': 'success',
  },
];

final Map<String, dynamic> mockAiSystemStatus = {
  'isOnline': true,
  'currentLoad': 0.45,
  'activeModels': ['maya-core-v2', 'maya-analytics-v1'],
  'lastSyncTime': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
  'version': '2.4.1',
};
