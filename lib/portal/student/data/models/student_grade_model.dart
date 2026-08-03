class StudentGradeModel {
  final String id;
  final String subject;
  final String teacher;
  final String term;
  final double percentage;
  final String letterGrade;
  final double credits;

  StudentGradeModel({
    required this.id,
    required this.subject,
    required this.teacher,
    required this.term,
    required this.percentage,
    required this.letterGrade,
    required this.credits,
  });
}
