import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/academic_models.dart';

final academicsRepositoryProvider = Provider<AcademicsRepository>((ref) {
  return AcademicsRepository();
});

class AcademicsRepository {
  final List<AcademicYear> _years = [
    AcademicYear(
      id: 'AY-26-27',
      name: '2026 / 2027',
      startDate: DateTime(2026, 8, 15),
      endDate: DateTime(2027, 6, 15),
      isActive: true,
    ),
    AcademicYear(
      id: 'AY-25-26',
      name: '2025 / 2026',
      startDate: DateTime(2025, 8, 15),
      endDate: DateTime(2026, 6, 15),
      isActive: false,
    ),
  ];
  
  final List<AcademicTerm> _terms = [
    AcademicTerm(id: 'T1-AY-26-27', yearId: 'AY-26-27', name: 'Term 1', startDate: DateTime(2026, 8, 15), endDate: DateTime(2026, 12, 15)),
    AcademicTerm(id: 'T2-AY-26-27', yearId: 'AY-26-27', name: 'Term 2', startDate: DateTime(2027, 1, 10), endDate: DateTime(2027, 3, 30)),
    AcademicTerm(id: 'T3-AY-26-27', yearId: 'AY-26-27', name: 'Term 3', startDate: DateTime(2027, 4, 15), endDate: DateTime(2027, 6, 15)),
  ];

  final List<CurriculumModel> _curricula = [
    CurriculumModel(
      id: 'CUR-INT',
      name: 'International Curriculum',
      description: 'Global standard curriculum focusing on inquiry-based learning.',
      supportedGrades: ['Early Years', '1', '2', '3', '4', '5', '6', '7', '8'],
      subjectCount: 24,
    ),
    CurriculumModel(
      id: 'CUR-IGCSE',
      name: 'IGCSE & A-Levels',
      description: 'British academic curriculum offering specialized subjects for senior students.',
      supportedGrades: ['9', '10', '11', '12'],
      subjectCount: 18,
    ),
  ];

  final List<GradeLevelModel> _grades = [
    GradeLevelModel(id: 'G1', name: 'Grade 1', code: 'G1', section: 'Primary', curriculum: 'International Curriculum', ageRange: '6-7'),
    GradeLevelModel(id: 'G2', name: 'Grade 2', code: 'G2', section: 'Primary', curriculum: 'International Curriculum', ageRange: '7-8'),
  ];

  final List<AcademicSubject> _subjects = [
    AcademicSubject(id: 'SUB-M1', code: 'MATH-01', name: 'Primary Mathematics', department: 'Mathematics', gradeLevels: ['1', '2', '3', '4', '5'], teacherCount: 6, classCount: 12, assessmentType: 'Mixed'),
    AcademicSubject(id: 'SUB-E1', code: 'ENG-01', name: 'Primary English', department: 'English', gradeLevels: ['1', '2', '3', '4', '5'], teacherCount: 8, classCount: 12, assessmentType: 'Coursework'),
  ];
  
  final List<AcademicAssessment> _assessments = [
    AcademicAssessment(id: 'A-1', title: 'Mid-Term Math Exam', type: 'Midterm', subject: 'Primary Mathematics', gradeLevel: 'Grade 1', className: '1A', date: DateTime.now().add(const Duration(days: 14)), teacher: 'Mr. Rivera', status: 'Upcoming'),
  ];

  final List<GradingScale> _gradingScales = [
    GradingScale(grade: 'A', minPercentage: 90, maxPercentage: 100, gpa: '4.0', description: 'Excellent'),
    GradingScale(grade: 'B', minPercentage: 80, maxPercentage: 89, gpa: '3.0', description: 'Good'),
    GradingScale(grade: 'C', minPercentage: 70, maxPercentage: 79, gpa: '2.0', description: 'Satisfactory'),
  ];

  final List<SubjectPerformance> _performance = [
    SubjectPerformance(id: 'P-1', subjectName: 'Mathematics', gradeLevel: 'Grade 6', className: '6A', averageScore: 84.5, studentsAssessed: 24, totalStudents: 25, completionRate: 0.96, trend: 'Improving'),
  ];

  Future<List<AcademicYear>> getAcademicYears() async => _years;
  Future<void> addAcademicYear(AcademicYear year) async {
    if (year.isActive) {
      for (var i = 0; i < _years.length; i++) {
        _years[i] = AcademicYear(id: _years[i].id, name: _years[i].name, startDate: _years[i].startDate, endDate: _years[i].endDate, isActive: false);
      }
    }
    _years.add(year);
  }

  Future<List<AcademicTerm>> getTerms(String yearId) async => _terms.where((t) => t.yearId == yearId).toList();
  Future<void> addTerm(AcademicTerm term) async => _terms.add(term);

  Future<List<CurriculumModel>> getCurricula(String yearId) async => _curricula;
  Future<void> addCurriculum(CurriculumModel curriculum) async => _curricula.add(curriculum);

  Future<List<GradeLevelModel>> getGradeLevels(String yearId) async => _grades;
  Future<void> addGradeLevel(GradeLevelModel grade) async => _grades.add(grade);

  Future<List<AcademicSubject>> getSubjects(String yearId) async => _subjects;
  Future<void> addSubject(AcademicSubject subject) async => _subjects.add(subject);

  Future<List<AcademicAssessment>> getAssessments(String yearId, String termId) async => _assessments;
  Future<void> addAssessment(AcademicAssessment assessment) async => _assessments.add(assessment);

  Future<List<GradingScale>> getGradingScales() async => _gradingScales;
  Future<void> addGradingScale(GradingScale scale) async => _gradingScales.add(scale);

  Future<List<SubjectPerformance>> getPerformance(String yearId, String termId) async => _performance;
}
