class ReportModel {
  final String id;
  final String title;
  final String type; // 'Academic', 'Attendance', 'Student', 'Therapy', 'Custom'
  final String studentName;
  final String studentId;
  final String grade;
  final DateTime createdAt;
  final String generatedBy;
  final String status; // 'Ready', 'Pending', 'Processing', 'Failed'
  final String? fileUrl;
  final String description;
  final int? pageCount;

  const ReportModel({
    required this.id,
    required this.title,
    required this.type,
    required this.studentName,
    required this.studentId,
    required this.grade,
    required this.createdAt,
    required this.generatedBy,
    required this.status,
    this.fileUrl,
    required this.description,
    this.pageCount,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      studentName: json['studentName'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      generatedBy: json['generatedBy'] as String? ?? 'System',
      status: json['status'] as String,
      fileUrl: json['fileUrl'] as String?,
      description: json['description'] as String? ?? '',
      pageCount: json['pageCount'] as int?,
    );
  }

  ReportModel copyWith({
    String? id,
    String? title,
    String? type,
    String? studentName,
    String? studentId,
    String? grade,
    DateTime? createdAt,
    String? generatedBy,
    String? status,
    String? fileUrl,
    String? description,
    int? pageCount,
  }) {
    return ReportModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
      grade: grade ?? this.grade,
      createdAt: createdAt ?? this.createdAt,
      generatedBy: generatedBy ?? this.generatedBy,
      status: status ?? this.status,
      fileUrl: fileUrl ?? this.fileUrl,
      description: description ?? this.description,
      pageCount: pageCount ?? this.pageCount,
    );
  }
}
