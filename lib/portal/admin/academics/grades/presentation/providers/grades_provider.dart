import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/grades/data/models/grade_model.dart';
import 'package:maya_flutter/portal/admin/academics/grades/data/repositories/grades_repository.dart';

class GradesState {
  final bool isLoading;
  final List<GradeEntryModel> grades;
  final List<AssessmentModel> assessments;
  final GradeSummary? summary;
  final GradeAnalytics? analytics;
  final String classFilter;
  final String termFilter;
  final String yearFilter;
  final String searchQuery;
  final String? error;

  GradesState({
    this.isLoading = false,
    this.grades = const [],
    this.assessments = const [],
    this.summary,
    this.analytics,
    this.classFilter = 'All Classes',
    this.termFilter = 'All Terms',
    this.yearFilter = 'All Years',
    this.searchQuery = '',
    this.error,
  });

  GradesState copyWith({
    bool? isLoading,
    List<GradeEntryModel>? grades,
    List<AssessmentModel>? assessments,
    GradeSummary? summary,
    GradeAnalytics? analytics,
    String? classFilter,
    String? termFilter,
    String? yearFilter,
    String? searchQuery,
    String? error,
  }) {
    return GradesState(
      isLoading: isLoading ?? this.isLoading,
      grades: grades ?? this.grades,
      assessments: assessments ?? this.assessments,
      summary: summary ?? this.summary,
      analytics: analytics ?? this.analytics,
      classFilter: classFilter ?? this.classFilter,
      termFilter: termFilter ?? this.termFilter,
      yearFilter: yearFilter ?? this.yearFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }
}

class GradesNotifier extends StateNotifier<GradesState> {
  final GradesRepository _repo;

  GradesNotifier(this._repo) : super(GradesState()) {
    fetchData();
  }

  Future<void> fetchData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final grades = await _repo.getGrades(
        classFilter: state.classFilter,
        termFilter: state.termFilter,
        yearFilter: state.yearFilter,
      );
      final assessments = await _repo.getAssessments();
      final summary = await _repo.getSummary();
      final analytics = await _repo.getAnalytics();

      state = state.copyWith(
        isLoading: false,
        grades: grades,
        assessments: assessments,
        summary: summary,
        analytics: analytics,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setClassFilter(String filter) {
    state = state.copyWith(classFilter: filter);
    fetchData();
  }

  void setYearFilter(String filter) {
    state = state.copyWith(yearFilter: filter);
    fetchData();
  }

  void setTermFilter(String filter) {
    state = state.copyWith(termFilter: filter);
    fetchData();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> updateGrade(
      String id, double newScore, String newStatus, String? feedback) async {
    final index = state.grades.indexWhere((g) => g.id == id);
    if (index == -1) return;

    final oldGrades = List<GradeEntryModel>.from(state.grades);
    final optimisticGrade = oldGrades[index]
        .copyWith(score: newScore, status: newStatus, feedback: feedback);

    final newGrades = List<GradeEntryModel>.from(state.grades)
      ..[index] = optimisticGrade;
    state = state.copyWith(grades: newGrades);

    try {
      await _repo.updateGrade(id, newScore, newStatus, feedback);
      final newSummary = await _repo.getSummary();
      state = state.copyWith(summary: newSummary);
    } catch (e) {
      state =
          state.copyWith(grades: oldGrades, error: 'Failed to update grade');
    }
  }

  Future<void> createAssessment(AssessmentModel assessment) async {
    try {
      await _repo.createAssessment(assessment);
      fetchData(); // Refresh everything since new blank grades are generated
    } catch (e) {
      state = state.copyWith(error: 'Failed to create assessment');
    }
  }

  List<GradeEntryModel> get filteredGrades {
    if (state.searchQuery.isEmpty) return state.grades;
    return state.grades.where((g) {
      return g.studentName
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase()) ||
          g.assessmentName
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase());
    }).toList();
  }
}

final gradesProvider =
    StateNotifierProvider<GradesNotifier, GradesState>((ref) {
  return GradesNotifier(ref.watch(gradesRepositoryProvider));
});
