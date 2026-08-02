class TimetableSession {
  final String id;
  final String classId; // e.g. Grade 6A
  final String subjectId;
  final String teacherId;
  final String roomId;
  final int dayOfWeek; // 1 = Monday, 5 = Friday
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String type; // Lecture, Lab, Break

  TimetableSession({
    required this.id,
    required this.classId,
    required this.subjectId,
    required this.teacherId,
    required this.roomId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.type,
  });

  factory TimetableSession.fromJson(Map<String, dynamic> json) {
    return TimetableSession(
      id: json['id'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      subjectId: json['subjectId'] as String? ?? '',
      teacherId: json['teacherId'] as String? ?? '',
      roomId: json['roomId'] as String? ?? '',
      dayOfWeek: json['dayOfWeek'] as int? ?? 1,
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      type: json['type'] as String? ?? 'Lecture',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'classId': classId,
      'subjectId': subjectId,
      'teacherId': teacherId,
      'roomId': roomId,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'type': type,
    };
  }
}
