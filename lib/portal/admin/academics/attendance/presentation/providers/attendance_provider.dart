import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/data/models/attendance_model.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/data/repositories/attendance_repository.dart';

class AttendanceState {
  final bool isLoading;
  final List<DailyAttendanceRecord> records;
  final AttendanceSummary? summary;
  final AttendanceAnalytics? analytics;
  final DateTime selectedDate;
  final String classFilter;
  final String searchQuery;
  final String statusFilter;
  final String? error;

  AttendanceState({
    this.isLoading = false,
    this.records = const [],
    this.summary,
    this.analytics,
    required this.selectedDate,
    this.classFilter = 'All Classes',
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.error,
  });

  AttendanceState copyWith({
    bool? isLoading,
    List<DailyAttendanceRecord>? records,
    AttendanceSummary? summary,
    AttendanceAnalytics? analytics,
    DateTime? selectedDate,
    String? classFilter,
    String? searchQuery,
    String? statusFilter,
    String? error,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      records: records ?? this.records,
      summary: summary ?? this.summary,
      analytics: analytics ?? this.analytics,
      selectedDate: selectedDate ?? this.selectedDate,
      classFilter: classFilter ?? this.classFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      error: error,
    );
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final AttendanceRepository _repo;

  AttendanceNotifier(this._repo)
      : super(AttendanceState(selectedDate: DateTime.now())) {
    fetchData();
  }

  Future<void> fetchData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final records = await _repo.getAttendanceRecords(state.selectedDate,
          classFilter: state.classFilter);
      final summary = await _repo.getAttendanceSummary(state.selectedDate);
      final analytics = await _repo.getAttendanceAnalytics();

      state = state.copyWith(
        isLoading: false,
        records: records,
        summary: summary,
        analytics: analytics,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
    fetchData();
  }

  void setClassFilter(String classFilter) {
    state = state.copyWith(classFilter: classFilter);
    fetchData();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String status) {
    state = state.copyWith(statusFilter: status);
  }

  Future<void> updateAttendance(String recordId, String status,
      {String? notes}) async {
    // Optimistic update
    final index = state.records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    final oldRecords = List<DailyAttendanceRecord>.from(state.records);
    final optimisticRecord = oldRecords[index].copyWith(
      status: status,
      notes: notes,
      checkInTime:
          status == 'present' || status == 'late' ? DateTime.now() : null,
      recordedBy: 'Admin (You)',
    );

    final newRecords = List<DailyAttendanceRecord>.from(state.records)
      ..[index] = optimisticRecord;
    state = state.copyWith(records: newRecords);

    try {
      await _repo.updateAttendance(recordId, status, notes);
      // Re-fetch summary after update
      final newSummary = await _repo.getAttendanceSummary(state.selectedDate);
      state = state.copyWith(summary: newSummary);
    } catch (e) {
      // Revert on error
      state = state.copyWith(
          records: oldRecords, error: 'Failed to update attendance');
    }
  }

  List<DailyAttendanceRecord> get filteredRecords {
    return state.records.where((r) {
      final matchesSearch = r.studentName
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase()) ||
          r.studentId.toLowerCase().contains(state.searchQuery.toLowerCase());
      final matchesStatus = state.statusFilter == 'All' ||
          r.status.toLowerCase() == state.statusFilter.toLowerCase();
      return matchesSearch && matchesStatus;
    }).toList();
  }
}

final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  return AttendanceNotifier(ref.watch(attendanceRepositoryProvider));
});
