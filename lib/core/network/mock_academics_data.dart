final List<Map<String, dynamic>> mockAcademicYears = [
  {
    'id': 'AY-26-27',
    'name': '2026 / 2027',
    'startDate': '2026-08-15',
    'endDate': '2027-06-15',
    'isActive': true,
  },
  {
    'id': 'AY-25-26',
    'name': '2025 / 2026',
    'startDate': '2025-08-15',
    'endDate': '2026-06-15',
    'isActive': false,
  },
];

final List<Map<String, dynamic>> mockAcademicTerms = [
  {'id': 'T1-AY-26-27', 'yearId': 'AY-26-27', 'name': 'Term 1', 'startDate': '2026-08-15', 'endDate': '2026-12-15'},
  {'id': 'T2-AY-26-27', 'yearId': 'AY-26-27', 'name': 'Term 2', 'startDate': '2027-01-10', 'endDate': '2027-03-30'},
  {'id': 'T3-AY-26-27', 'yearId': 'AY-26-27', 'name': 'Term 3', 'startDate': '2027-04-15', 'endDate': '2027-06-15'},
];

final List<Map<String, dynamic>> mockCurricula = [
  {
    'id': 'CUR-INT',
    'name': 'International Curriculum',
    'description': 'Global standard curriculum focusing on inquiry-based learning.',
    'supportedGrades': ['Early Years', '1', '2', '3', '4', '5', '6', '7', '8'],
    'subjectCount': 24,
  },
  {
    'id': 'CUR-IGCSE',
    'name': 'IGCSE & A-Levels',
    'description': 'British academic curriculum offering specialized subjects for senior students.',
    'supportedGrades': ['9', '10', '11', '12'],
    'subjectCount': 18,
  },
];

final List<Map<String, dynamic>> mockGradeLevels = [
  {'id': 'G1', 'name': 'Grade 1', 'code': 'G1', 'section': 'Primary', 'curriculum': 'International Curriculum', 'ageRange': '6-7'},
  {'id': 'G2', 'name': 'Grade 2', 'code': 'G2', 'section': 'Primary', 'curriculum': 'International Curriculum', 'ageRange': '7-8'},
];

final List<Map<String, dynamic>> mockAcademicSubjects = [
  {'id': 'SUB-M1', 'code': 'MATH-01', 'name': 'Primary Mathematics', 'department': 'Mathematics', 'gradeLevels': ['1', '2', '3', '4', '5'], 'teacherCount': 6, 'classCount': 12, 'assessmentType': 'Mixed'},
  {'id': 'SUB-E1', 'code': 'ENG-01', 'name': 'Primary English', 'department': 'English', 'gradeLevels': ['1', '2', '3', '4', '5'], 'teacherCount': 8, 'classCount': 12, 'assessmentType': 'Coursework'},
];

final List<Map<String, dynamic>> mockAcademicAssessments = [
  {'id': 'A-1', 'title': 'Mid-Term Math Exam', 'type': 'Midterm', 'subject': 'Primary Mathematics', 'gradeLevel': 'Grade 1', 'className': '1A', 'date': '2026-10-15', 'teacher': 'Mr. Rivera', 'status': 'Upcoming'},
];

final List<Map<String, dynamic>> mockGradingScales = [
  {'grade': 'A', 'minPercentage': 90, 'maxPercentage': 100, 'gpa': '4.0', 'description': 'Excellent'},
  {'grade': 'B', 'minPercentage': 80, 'maxPercentage': 89, 'gpa': '3.0', 'description': 'Good'},
  {'grade': 'C', 'minPercentage': 70, 'maxPercentage': 79, 'gpa': '2.0', 'description': 'Satisfactory'},
];

final List<Map<String, dynamic>> mockSubjectPerformance = [
  {'id': 'P-1', 'subjectName': 'Mathematics', 'gradeLevel': 'Grade 6', 'className': '6A', 'averageScore': 84.5, 'studentsAssessed': 24, 'totalStudents': 25, 'completionRate': 0.96, 'trend': 'Improving'},
];
