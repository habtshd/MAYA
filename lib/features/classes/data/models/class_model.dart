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
}
