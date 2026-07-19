class TransportRoute {
  final String id;
  final String routeName;
  final String busNumber;
  final String driverName;
  final String driverPhone;
  final int capacity;
  final List<String> studentIds;
  final List<String> stops;

  TransportRoute({
    required this.id,
    required this.routeName,
    required this.busNumber,
    required this.driverName,
    required this.driverPhone,
    required this.capacity,
    required this.studentIds,
    required this.stops,
  });

  factory TransportRoute.fromJson(Map<String, dynamic> json) {
    return TransportRoute(
      id: json['id'] as String? ?? '',
      routeName: json['routeName'] as String? ?? '',
      busNumber: json['busNumber'] as String? ?? '',
      driverName: json['driverName'] as String? ?? '',
      driverPhone: json['driverPhone'] as String? ?? '',
      capacity: json['capacity'] as int? ?? 0,
      studentIds: List<String>.from(json['studentIds'] ?? []),
      stops: List<String>.from(json['stops'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'routeName': routeName,
      'busNumber': busNumber,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'capacity': capacity,
      'studentIds': studentIds,
      'stops': stops,
    };
  }

  int get availableSeats => capacity - studentIds.length;
}
