class MockHostelData {
  static List<Map<String, dynamic>> get mockHostels => [
        {
          'id': 'h-1',
          'name': 'Lincoln Hall',
          'capacity': 120,
          'wardenId': 'stf-001',
          'wardenName': 'Sarah Jenkins',
          'gender': 'Girls',
        },
        {
          'id': 'h-2',
          'name': 'Washington Hall',
          'capacity': 150,
          'wardenId': 'stf-002',
          'wardenName': 'Michael Ross',
          'gender': 'Boys',
        },
      ];

  static List<Map<String, dynamic>> get mockRooms => [
        {
          'id': 'r-1',
          'hostelId': 'h-1',
          'roomNumber': '101',
          'capacity': 4,
          'currentOccupants': ['STU001', 'STU002'],
        },
        {
          'id': 'r-2',
          'hostelId': 'h-1',
          'roomNumber': '102',
          'capacity': 4,
          'currentOccupants': [],
        },
        {
          'id': 'r-3',
          'hostelId': 'h-2',
          'roomNumber': '201',
          'capacity': 2,
          'currentOccupants': ['STU003'],
        },
      ];
}
