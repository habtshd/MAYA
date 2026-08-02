import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/reports/data/models/report_model.dart';
import 'package:maya_flutter/portal/admin/reports/data/repositories/reports_repository.dart';

class ReportsState {
  final bool isLoading;
  final List<ReportModel> reports;
  final String
      typeFilter; // 'All', 'Academic', 'Attendance', 'Student', 'Therapy', 'Custom'
  final String
      statusFilter; // 'All Statuses', 'Ready', 'Pending', 'Processing', 'Failed'
  final String gradeFilter;
  final String searchQuery;
  final String? error;
  final bool isGenerating;

  const ReportsState({
    this.isLoading = false,
    this.reports = const [],
    this.typeFilter = 'All',
    this.statusFilter = 'All Statuses',
    this.gradeFilter = 'All Grades',
    this.searchQuery = '',
    this.error,
    this.isGenerating = false,
  });

  ReportsState copyWith({
    bool? isLoading,
    List<ReportModel>? reports,
    String? typeFilter,
    String? statusFilter,
    String? gradeFilter,
    String? searchQuery,
    String? error,
    bool? isGenerating,
  }) {
    return ReportsState(
      isLoading: isLoading ?? this.isLoading,
      reports: reports ?? this.reports,
      typeFilter: typeFilter ?? this.typeFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      gradeFilter: gradeFilter ?? this.gradeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ReportsRepository _repo;

  ReportsNotifier(this._repo) : super(const ReportsState()) {
    fetchReports();
  }

  Future<void> fetchReports() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final reports = await _repo.getReports(
        type: state.typeFilter,
        status: state.statusFilter,
        grade: state.gradeFilter,
      );
      state = state.copyWith(isLoading: false, reports: reports);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setTypeFilter(String filter) {
    state = state.copyWith(typeFilter: filter);
    fetchReports();
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
    fetchReports();
  }

  void setGradeFilter(String filter) {
    state = state.copyWith(gradeFilter: filter);
    fetchReports();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> generateReport({
    required String type,
    required String grade,
    required String title,
  }) async {
    state = state.copyWith(isGenerating: true, error: null);
    try {
      final newReport = await _repo.generateReport(
        type: type,
        grade: grade,
        title: title,
      );
      final updated = [newReport, ...state.reports];
      state = state.copyWith(isGenerating: false, reports: updated);
    } catch (e) {
      state = state.copyWith(
          isGenerating: false, error: 'Failed to generate report');
    }
  }

  List<ReportModel> get filteredReports {
    var list = state.reports;
    if (state.typeFilter != 'All') {
      list = list.where((r) => r.type == state.typeFilter).toList();
    }
    if (state.statusFilter != 'All Statuses') {
      list = list.where((r) => r.status == state.statusFilter).toList();
    }
    if (state.gradeFilter != 'All Grades') {
      list = list.where((r) => r.grade == state.gradeFilter).toList();
    }
    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      list = list
          .where((r) =>
              r.title.toLowerCase().contains(q) ||
              r.studentName.toLowerCase().contains(q) ||
              r.generatedBy.toLowerCase().contains(q) ||
              r.type.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }
}

final reportsProvider =
    StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  return ReportsNotifier(ref.watch(reportsRepositoryProvider));
});
