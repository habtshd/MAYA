class RoomModel {
  final String id;
  final String name;
  final String type; // Classroom, Lab, Library, Gym
  final int capacity;
  final String building;
  final String floor;

  RoomModel({
    required this.id,
    required this.name,
    required this.type,
    required this.capacity,
    required this.building,
    required this.floor,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'Classroom',
      capacity: json['capacity'] as int? ?? 30,
      building: json['building'] as String? ?? 'Main',
      floor: json['floor'] as String? ?? '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'capacity': capacity,
      'building': building,
      'floor': floor,
    };
  }
}
