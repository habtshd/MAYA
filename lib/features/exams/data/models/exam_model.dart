class ExamModel {
  final String id;
  final String title;
  final String termId;
  final String academicYear;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // 'Upcoming', 'Active', 'Completed', 'Draft'

  ExamModel({
    required this.id,
    required this.title,
    required this.termId,
    required this.academicYear,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'] as String,
      title: json['title'] as String,
      termId: json['termId'] as String,
      academicYear: json['academicYear'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'termId': termId,
      'academicYear': academicYear,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status,
    };
  }
}

class ExamScheduleModel {
  final String id;
  final String examId;
  final String subjectId;
  final String subjectName;
  final DateTime date;
  final String timeString; // e.g. "09:00 AM - 11:00 AM"
  final String roomId;
  final String invigilatorId;

  ExamScheduleModel({
    required this.id,
    required this.examId,
    required this.subjectId,
    required this.subjectName,
    required this.date,
    required this.timeString,
    required this.roomId,
    required this.invigilatorId,
  });

  factory ExamScheduleModel.fromJson(Map<String, dynamic> json) {
    return ExamScheduleModel(
      id: json['id'] as String,
      examId: json['examId'] as String,
      subjectId: json['subjectId'] as String,
      subjectName: json['subjectName'] as String,
      date: DateTime.parse(json['date'] as String),
      timeString: json['timeString'] as String,
      roomId: json['roomId'] as String,
      invigilatorId: json['invigilatorId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'examId': examId,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'date': date.toIso8601String(),
      'timeString': timeString,
      'roomId': roomId,
      'invigilatorId': invigilatorId,
    };
  }
}
