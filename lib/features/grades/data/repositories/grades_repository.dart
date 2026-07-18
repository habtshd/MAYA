import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/grade_model.dart';

class GradesRepository {
  final List<AssessmentModel> _mockAssessments = [
    AssessmentModel(id: 'AS1', name: 'Midterm Exam', subject: 'Mathematics', classId: 'Grade 10 - A', maxScore: 100, date: DateTime.now().subtract(const Duration(days: 10)), category: 'Exam', weight: 30),
    AssessmentModel(id: 'AS2', name: 'History Essay', subject: 'History', classId: 'Grade 10 - A', maxScore: 50, date: DateTime.now().subtract(const Duration(days: 5)), category: 'Homework', weight: 15),
  ];

  final List<GradeEntryModel> _mockGrades = [
    const GradeEntryModel(id: 'G1', studentId: 'S1', studentName: 'Alice Johnson', avatarUrl: '', classId: 'Grade 10 - A', subject: 'Mathematics', assessmentId: 'AS1', assessmentName: 'Midterm Exam', score: 85, maxScore: 100, status: 'Published'),
    const GradeEntryModel(id: 'G2', studentId: 'S2', studentName: 'Bob Williams', avatarUrl: '', classId: 'Grade 10 - A', subject: 'Mathematics', assessmentId: 'AS1', assessmentName: 'Midterm Exam', score: 92, maxScore: 100, status: 'Published'),
    const GradeEntryModel(id: 'G3', studentId: 'S3', studentName: 'Charlie Brown', avatarUrl: '', classId: 'Grade 10 - A', subject: 'Mathematics', assessmentId: 'AS1', assessmentName: 'Midterm Exam', score: 76, maxScore: 100, status: 'Draft'),
    const GradeEntryModel(id: 'G4', studentId: 'S4', studentName: 'Diana Prince', avatarUrl: '', classId: 'Grade 10 - A', subject: 'History', assessmentId: 'AS2', assessmentName: 'History Essay', score: 45, maxScore: 50, status: 'Not Graded'),
  ];

  Future<List<GradeEntryModel>> getGrades({String? classFilter, String? termFilter, String? yearFilter}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    var results = List<GradeEntryModel>.from(_mockGrades);
    if (classFilter != null && classFilter != 'All Classes') {
      results = results.where((g) => g.classId == classFilter).toList();
    }
    return results;
  }
  
  Future<List<AssessmentModel>> getAssessments() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_mockAssessments);
  }

  Future<GradeSummary> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const GradeSummary(
      totalStudents: 124,
      averageGrade: 84.5,
      highestGrade: 98.0,
      lowestGrade: 65.0,
      pendingAssessments: 3,
    );
  }

  Future<GradeAnalytics> getAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const GradeAnalytics(
      gradeDistribution: [
        DistributionPoint(gradeLabel: 'A', count: 45),
        DistributionPoint(gradeLabel: 'B', count: 50),
        DistributionPoint(gradeLabel: 'C', count: 20),
        DistributionPoint(gradeLabel: 'D', count: 7),
        DistributionPoint(gradeLabel: 'F', count: 2),
      ],
      averageTrend: [
        TrendPoint(period: 'Term 1', average: 81.0),
        TrendPoint(period: 'Term 2', average: 83.5),
        TrendPoint(period: 'Term 3', average: 84.5),
      ],
      topPerformers: ['Bob Williams', 'Alice Johnson', 'Eva Green'],
      needsSupport: ['Charlie Brown', 'Frank Ocean'],
    );
  }

  Future<void> updateGrade(String id, double newScore, String newStatus, String? feedback) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _mockGrades.indexWhere((g) => g.id == id);
    if (index != -1) {
      _mockGrades[index] = _mockGrades[index].copyWith(score: newScore, status: newStatus, feedback: feedback);
    }
  }

  Future<AssessmentModel> createAssessment(AssessmentModel assessment) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _mockAssessments.insert(0, assessment);
    // Auto-generate empty grades for students in that class
    final newGrades = ['Alice Johnson', 'Bob Williams', 'Charlie Brown', 'Diana Prince'].asMap().entries.map((e) => GradeEntryModel(
      id: 'G_${assessment.id}_${e.key}',
      studentId: 'S${e.key}',
      studentName: e.value,
      avatarUrl: '',
      classId: assessment.classId,
      subject: assessment.subject,
      assessmentId: assessment.id,
      assessmentName: assessment.name,
      score: 0,
      maxScore: assessment.maxScore,
      status: 'Not Graded',
    )).toList();
    _mockGrades.addAll(newGrades);
    return assessment;
  }
}

final gradesRepositoryProvider = Provider<GradesRepository>((ref) {
  return GradesRepository();
});
