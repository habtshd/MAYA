class PeriodModel {
  final String id;
  final String name; // e.g. Period 1, Break, Lunch
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String type; // Lecture, Break, Lunch, Assembly

  PeriodModel({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.type,
  });

  factory PeriodModel.fromJson(Map<String, dynamic> json) {
    return PeriodModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      type: json['type'] as String? ?? 'Lecture',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startTime': startTime,
      'endTime': endTime,
      'type': type,
    };
  }
}
