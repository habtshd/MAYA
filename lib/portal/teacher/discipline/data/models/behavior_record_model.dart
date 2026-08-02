class BehaviorRecordModel {
  final String id;
  final String studentId;
  final String type; // 'Merit', 'Demerit', 'Infraction'
  final int points; // + for merit, - for demerit
  final String description;
  final String reportedBy; // staffId
  final DateTime date;
  final String status; // 'Active', 'Resolved'

  BehaviorRecordModel({
    required this.id,
    required this.studentId,
    required this.type,
    required this.points,
    required this.description,
    required this.reportedBy,
    required this.date,
    required this.status,
  });

  factory BehaviorRecordModel.fromJson(Map<String, dynamic> json) {
    return BehaviorRecordModel(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      type: json['type'] as String,
      points: json['points'] as int,
      description: json['description'] as String,
      reportedBy: json['reportedBy'] as String,
      date: DateTime.parse(json['date'] as String),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'type': type,
      'points': points,
      'description': description,
      'reportedBy': reportedBy,
      'date': date.toIso8601String(),
      'status': status,
    };
  }

  BehaviorRecordModel copyWith({
    String? id,
    String? studentId,
    String? type,
    int? points,
    String? description,
    String? reportedBy,
    DateTime? date,
    String? status,
  }) {
    return BehaviorRecordModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      type: type ?? this.type,
      points: points ?? this.points,
      description: description ?? this.description,
      reportedBy: reportedBy ?? this.reportedBy,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }
}
