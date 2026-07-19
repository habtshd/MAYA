class MockCanteenData {
  static List<Map<String, dynamic>> get mockMealPlans => [
    {
      'id': 'mp-1',
      'studentId': 'STU001',
      'studentName': 'Alice Smith',
      'planType': 'Full Board',
      'balance': 50.00,
      'dietaryRestrictions': ['Nut Allergy', 'Vegetarian'],
    },
    {
      'id': 'mp-2',
      'studentId': 'STU002',
      'studentName': 'Bob Jones',
      'planType': 'Pay As You Go',
      'balance': 15.50,
      'dietaryRestrictions': [],
    },
    {
      'id': 'mp-3',
      'studentId': 'STU003',
      'studentName': 'Charlie Brown',
      'planType': 'Lunch Only',
      'balance': 0.00,
      'dietaryRestrictions': ['Lactose Intolerant'],
    },
  ];
}
