class VisitorModel {
  final String id;
  final String name;
  final String purpose;
  final String phone;
  final String hostId;
  final String hostName;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String status; // 'Active', 'CheckedOut'

  VisitorModel({
    required this.id,
    required this.name,
    required this.purpose,
    required this.phone,
    required this.hostId,
    required this.hostName,
    required this.checkInTime,
    this.checkOutTime,
    required this.status,
  });

  factory VisitorModel.fromJson(Map<String, dynamic> json) {
    return VisitorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      purpose: json['purpose'] as String,
      phone: json['phone'] as String,
      hostId: json['hostId'] as String,
      hostName: json['hostName'] as String,
      checkInTime: DateTime.parse(json['checkInTime'] as String),
      checkOutTime: json['checkOutTime'] != null ? DateTime.parse(json['checkOutTime'] as String) : null,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'purpose': purpose,
      'phone': phone,
      'hostId': hostId,
      'hostName': hostName,
      'checkInTime': checkInTime.toIso8601String(),
      'checkOutTime': checkOutTime?.toIso8601String(),
      'status': status,
    };
  }

  VisitorModel copyWith({
    String? id,
    String? name,
    String? purpose,
    String? phone,
    String? hostId,
    String? hostName,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? status,
  }) {
    return VisitorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      purpose: purpose ?? this.purpose,
      phone: phone ?? this.phone,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
    );
  }
}
