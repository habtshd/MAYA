class ClassModel {
  final String id;
  final String className;
  final String classCode;
  final String gradeLevel;
  final String section;
  final String academicYear;
  final List<ClassTeacherInfo> teachers;
  final int studentCount;
  final int capacity;
  final String room;
  final List<String> subjects;

  ClassModel({
    required this.id,
    required this.className,
    required this.classCode,
    required this.gradeLevel,
    required this.section,
    required this.academicYear,
    required this.teachers,
    required this.studentCount,
    required this.capacity,
    required this.room,
    required this.subjects,
  });
}

class ClassTeacherInfo {
  final String id;
  final String name;
  final String role; // Class Teacher, Subject Teacher
  final String avatarUrl;

  ClassTeacherInfo({
    required this.id,
    required this.name,
    required this.role,
    required this.avatarUrl,
  });

  factory ClassTeacherInfo.fromJson(Map<String, dynamic> json) {
    return ClassTeacherInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'avatarUrl': avatarUrl,
    };
  }
}

extension ClassModelJson on ClassModel {
  static ClassModel fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['id'] ?? '',
      className: json['className'] ?? '',
      classCode: json['classCode'] ?? '',
      gradeLevel: json['gradeLevel'] ?? '',
      section: json['section'] ?? '',
      academicYear: json['academicYear'] ?? '',
      teachers: (json['teachers'] as List<dynamic>?)
              ?.map((e) => ClassTeacherInfo.fromJson(e))
              .toList() ??
          [],
      studentCount: json['studentCount'] ?? 0,
      capacity: json['capacity'] ?? 0,
      room: json['room'] ?? '',
      subjects: (json['subjects'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'className': className,
      'classCode': classCode,
      'gradeLevel': gradeLevel,
      'section': section,
      'academicYear': academicYear,
      'teachers': teachers.map((e) => e.toJson()).toList(),
      'studentCount': studentCount,
      'capacity': capacity,
      'room': room,
      'subjects': subjects,
    };
  }
}
