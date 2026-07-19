class HostelModel {
  final String id;
  final String name;
  final int capacity;
  final String wardenId;
  final String wardenName;
  final String gender; // 'Boys', 'Girls', 'Mixed'

  HostelModel({
    required this.id,
    required this.name,
    required this.capacity,
    required this.wardenId,
    required this.wardenName,
    required this.gender,
  });

  factory HostelModel.fromJson(Map<String, dynamic> json) {
    return HostelModel(
      id: json['id'] as String,
      name: json['name'] as String,
      capacity: json['capacity'] as int,
      wardenId: json['wardenId'] as String,
      wardenName: json['wardenName'] as String,
      gender: json['gender'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'capacity': capacity,
      'wardenId': wardenId,
      'wardenName': wardenName,
      'gender': gender,
    };
  }

  HostelModel copyWith({
    String? id,
    String? name,
    int? capacity,
    String? wardenId,
    String? wardenName,
    String? gender,
  }) {
    return HostelModel(
      id: id ?? this.id,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
      wardenId: wardenId ?? this.wardenId,
      wardenName: wardenName ?? this.wardenName,
      gender: gender ?? this.gender,
    );
  }
}

class RoomModel {
  final String id;
  final String hostelId;
  final String roomNumber;
  final int capacity;
  final List<String> currentOccupants; // List of student IDs

  RoomModel({
    required this.id,
    required this.hostelId,
    required this.roomNumber,
    required this.capacity,
    required this.currentOccupants,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] as String,
      hostelId: json['hostelId'] as String,
      roomNumber: json['roomNumber'] as String,
      capacity: json['capacity'] as int,
      currentOccupants: List<String>.from(json['currentOccupants'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hostelId': hostelId,
      'roomNumber': roomNumber,
      'capacity': capacity,
      'currentOccupants': currentOccupants,
    };
  }

  RoomModel copyWith({
    String? id,
    String? hostelId,
    String? roomNumber,
    int? capacity,
    List<String>? currentOccupants,
  }) {
    return RoomModel(
      id: id ?? this.id,
      hostelId: hostelId ?? this.hostelId,
      roomNumber: roomNumber ?? this.roomNumber,
      capacity: capacity ?? this.capacity,
      currentOccupants: currentOccupants ?? this.currentOccupants,
    );
  }
}
