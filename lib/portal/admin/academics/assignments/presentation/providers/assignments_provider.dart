import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/data/models/assignment_model.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/data/repositories/assignment_repository.dart';

class AssignmentsState {
  final bool isLoading;
  final List<Assignment> assignments;
  final AssignmentSummary? summary;
  final AssignmentAnalytics? analytics;
  final String statusFilter;
  final String categoryFilter;
  final String searchQuery;
  final String? error;

  AssignmentsState({
    this.isLoading = false,
    this.assignments = const [],
    this.summary,
    this.analytics,
    this.statusFilter = 'All Statuses',
    this.categoryFilter = 'All Categories',
    this.searchQuery = '',
    this.error,
  });

  AssignmentsState copyWith({
    bool? isLoading,
    List<Assignment>? assignments,
    AssignmentSummary? summary,
    AssignmentAnalytics? analytics,
    String? statusFilter,
    String? categoryFilter,
    String? searchQuery,
    String? error,
  }) {
    return AssignmentsState(
      isLoading: isLoading ?? this.isLoading,
      assignments: assignments ?? this.assignments,
      summary: summary ?? this.summary,
      analytics: analytics ?? this.analytics,
      statusFilter: statusFilter ?? this.statusFilter,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }
}

class AssignmentsNotifier extends StateNotifier<AssignmentsState> {
  final AssignmentRepository _repo;

  AssignmentsNotifier(this._repo) : super(AssignmentsState()) {
    fetchData();
  }

  Future<void> fetchData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final assignments = await _repo.getAssignments(
        statusFilter: state.statusFilter,
        categoryFilter: state.categoryFilter,
      );
      final summary = await _repo.getSummary();
      final analytics = await _repo.getAnalytics();

      state = state.copyWith(
        isLoading: false,
        assignments: assignments,
        summary: summary,
        analytics: analytics,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
    fetchData();
  }

  void setCategoryFilter(String filter) {
    state = state.copyWith(categoryFilter: filter);
    fetchData();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> updateStatus(String id, String newStatus) async {
    final index = state.assignments.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final oldAssignments = List<Assignment>.from(state.assignments);
    final optimisticAssignment =
        oldAssignments[index].copyWith(status: newStatus);

    final newAssignments = List<Assignment>.from(state.assignments)
      ..[index] = optimisticAssignment;
    state = state.copyWith(assignments: newAssignments);

    try {
      await _repo.updateAssignmentStatus(id, newStatus);
      final newSummary = await _repo.getSummary();
      state = state.copyWith(summary: newSummary);
    } catch (e) {
      state = state.copyWith(
          assignments: oldAssignments,
          error: 'Failed to update assignment status');
    }
  }

  Future<void> createAssignment(Assignment assignment) async {
    try {
      final created = await _repo.createAssignment(assignment);
      final newAssignments = [created, ...state.assignments];
      final newSummary = await _repo.getSummary();
      state = state.copyWith(assignments: newAssignments, summary: newSummary);
    } catch (e) {
      state = state.copyWith(error: 'Failed to create assignment');
    }
  }

  Future<void> deleteAssignment(String id) async {
    final index = state.assignments.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final oldAssignments = List<Assignment>.from(state.assignments);
    final newAssignments = List<Assignment>.from(state.assignments)
      ..removeAt(index);
    state = state.copyWith(assignments: newAssignments);

    try {
      await _repo.deleteAssignment(id);
      final newSummary = await _repo.getSummary();
      state = state.copyWith(summary: newSummary);
    } catch (e) {
      state = state.copyWith(
          assignments: oldAssignments, error: 'Failed to delete assignment');
    }
  }

  List<Assignment> get filteredAssignments {
    return state.assignments.where((a) {
      final matchesSearch = a.title
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase()) ||
          a.assignedTo.toLowerCase().contains(state.searchQuery.toLowerCase());
      return matchesSearch;
    }).toList();
  }
}

final assignmentsProvider =
    StateNotifierProvider<AssignmentsNotifier, AssignmentsState>((ref) {
  return AssignmentsNotifier(ref.watch(assignmentRepositoryProvider));
});
