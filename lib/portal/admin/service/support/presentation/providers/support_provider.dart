import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/support/data/models/support_model.dart';
import 'package:maya_flutter/portal/admin/service/support/data/repositories/support_repository.dart';

class SupportState {
  final bool isLoading;
  final List<SupportCase> cases;
  final String statusFilter;   // 'All Statuses', 'New', 'In Progress', 'Monitoring', 'Resolved', 'Closed'
  final String priorityFilter; // 'All Priorities', 'Low', 'Medium', 'High', 'Urgent'
  final String searchQuery;
  final String? selectedCaseId;
  final String? error;
  final bool isSubmitting;

  const SupportState({
    this.isLoading = false,
    this.cases = const [],
    this.statusFilter = 'All Statuses',
    this.priorityFilter = 'All Priorities',
    this.searchQuery = '',
    this.selectedCaseId,
    this.error,
    this.isSubmitting = false,
  });

  SupportState copyWith({
    bool? isLoading,
    List<SupportCase>? cases,
    String? statusFilter,
    String? priorityFilter,
    String? searchQuery,
    String? selectedCaseId,
    String? error,
    bool? isSubmitting,
  }) {
    return SupportState(
      isLoading: isLoading ?? this.isLoading,
      cases: cases ?? this.cases,
      statusFilter: statusFilter ?? this.statusFilter,
      priorityFilter: priorityFilter ?? this.priorityFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCaseId: selectedCaseId ?? this.selectedCaseId,
      error: error,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class SupportNotifier extends StateNotifier<SupportState> {
  final SupportRepository _repo;

  SupportNotifier(this._repo) : super(const SupportState()) {
    fetchCases();
  }

  Future<void> fetchCases() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final cases = await _repo.getSupportCases(
        status: state.statusFilter,
        priority: state.priorityFilter,
      );
      state = state.copyWith(isLoading: false, cases: cases);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
    fetchCases();
  }

  void setPriorityFilter(String filter) {
    state = state.copyWith(priorityFilter: filter);
    fetchCases();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void selectCase(String? id) {
    state = state.copyWith(selectedCaseId: id);
  }

  Future<void> createCase({
    required String studentName,
    required String studentId,
    required String grade,
    required String supportType,
    required String priority,
    required String description,
    required String assignedTo,
    DateTime? nextFollowUp,
  }) async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final newCase = await _repo.createCase(
        studentName: studentName,
        studentId: studentId,
        grade: grade,
        supportType: supportType,
        priority: priority,
        description: description,
        assignedTo: assignedTo,
        nextFollowUp: nextFollowUp,
      );
      final updated = [newCase, ...state.cases];
      state = state.copyWith(isSubmitting: false, cases: updated);
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: 'Failed to create case');
    }
  }

  Future<void> updateStatus(String id, String newStatus) async {
    final prev = state.cases;
    final updated = prev.map((c) => c.id == id ? c.copyWith(status: newStatus) : c).toList();
    state = state.copyWith(cases: updated, error: null);
    try {
      await _repo.updateCaseStatus(id, newStatus);
    } catch (e) {
      state = state.copyWith(cases: prev, error: 'Failed to update status');
    }
  }

  Future<void> addNote(String caseId, String content, String author) async {
    final prev = state.cases;
    final newNote = SupportNote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      author: author,
      createdAt: DateTime.now(),
    );
    final updated = prev.map((c) {
      if (c.id == caseId) {
        return c.copyWith(history: [...c.history, newNote]);
      }
      return c;
    }).toList();
    state = state.copyWith(cases: updated);
    try {
      await _repo.addNote(caseId, content, author);
    } catch (e) {
      state = state.copyWith(cases: prev, error: 'Failed to add note');
    }
  }

  List<SupportCase> get filteredCases {
    var list = state.cases;
    if (state.statusFilter != 'All Statuses') {
      list = list.where((c) => c.status == state.statusFilter).toList();
    }
    if (state.priorityFilter != 'All Priorities') {
      list = list.where((c) => c.priority == state.priorityFilter).toList();
    }
    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      list = list.where((c) =>
        c.studentName.toLowerCase().contains(q) ||
        c.supportType.toLowerCase().contains(q) ||
        c.assignedTo.toLowerCase().contains(q) ||
        c.description.toLowerCase().contains(q)
      ).toList();
    }
    return list;
  }

  SupportCase? get selectedCase {
    if (state.selectedCaseId == null) return null;
    try {
      return state.cases.firstWhere((c) => c.id == state.selectedCaseId);
    } catch (_) {
      return null;
    }
  }
}

final supportProvider = StateNotifierProvider<SupportNotifier, SupportState>((ref) {
  return SupportNotifier(ref.watch(supportRepositoryProvider));
});
