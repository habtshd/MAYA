import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/staff_model.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/repositories/staff_repository.dart';

class StaffState {
  final bool isLoading;
  final List<StaffModel> staffList;
  final String? error;

  StaffState({this.isLoading = false, this.staffList = const [], this.error});

  StaffState copyWith(
      {bool? isLoading, List<StaffModel>? staffList, String? error}) {
    return StaffState(
      isLoading: isLoading ?? this.isLoading,
      staffList: staffList ?? this.staffList,
      error: error,
    );
  }
}

class StaffNotifier extends StateNotifier<StaffState> {
  final StaffRepository _repo;

  StaffNotifier(this._repo) : super(StaffState()) {
    fetchStaff();
  }

  Future<void> fetchStaff() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getStaffList();
      state = state.copyWith(isLoading: false, staffList: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<StaffModel?> addStaff(StaffModel staff) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final newStaff = await _repo.createStaff(staff);
      state = state.copyWith(
        isLoading: false,
        staffList: [...state.staffList, newStaff],
      );
      return newStaff;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }
}

final staffProvider = StateNotifierProvider<StaffNotifier, StaffState>((ref) {
  return StaffNotifier(ref.watch(staffRepositoryProvider));
});

class StaffFilterState {
  final String searchQuery;
  final String? departmentFilter;
  final String? statusFilter;
  final String sortBy;
  final bool sortAscending;

  StaffFilterState({
    this.searchQuery = '',
    this.departmentFilter,
    this.statusFilter,
    this.sortBy = 'name',
    this.sortAscending = true,
  });

  StaffFilterState copyWith({
    String? searchQuery,
    String? departmentFilter,
    String? statusFilter,
    String? sortBy,
    bool? sortAscending,
  }) {
    return StaffFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      departmentFilter: departmentFilter ?? this.departmentFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }
}

class StaffFilterNotifier extends StateNotifier<StaffFilterState> {
  StaffFilterNotifier() : super(StaffFilterState());

  void updateSearch(String query) => state = state.copyWith(searchQuery: query);
  void updateDepartment(String? dept) =>
      state = state.copyWith(departmentFilter: dept);
  void updateStatus(String? status) =>
      state = state.copyWith(statusFilter: status);

  void toggleSort(String field) {
    if (state.sortBy == field) {
      state = state.copyWith(sortAscending: !state.sortAscending);
    } else {
      state = state.copyWith(sortBy: field, sortAscending: true);
    }
  }

  void clearAllFilters() {
    state = StaffFilterState();
  }
}

final staffFilterProvider =
    StateNotifierProvider<StaffFilterNotifier, StaffFilterState>((ref) {
  return StaffFilterNotifier();
});

final filteredStaffProvider = Provider<List<StaffModel>>((ref) {
  final staffState = ref.watch(staffProvider);
  final filter = ref.watch(staffFilterProvider);

  var filtered = staffState.staffList.where((staff) {
    if (filter.searchQuery.isNotEmpty) {
      final query = filter.searchQuery.toLowerCase();
      final matchesName = staff.fullName.toLowerCase().contains(query);
      final matchesJob = staff.jobTitle.toLowerCase().contains(query);
      if (!matchesName && !matchesJob) return false;
    }

    if (filter.departmentFilter != null &&
        filter.departmentFilter!.isNotEmpty) {
      if (staff.department != filter.departmentFilter) return false;
    }

    if (filter.statusFilter != null && filter.statusFilter!.isNotEmpty) {
      if (staff.status != filter.statusFilter) return false;
    }

    return true;
  }).toList();

  filtered.sort((a, b) {
    int cmp;
    switch (filter.sortBy) {
      case 'name':
        cmp = a.fullName.compareTo(b.fullName);
        break;
      case 'department':
        cmp = a.department.compareTo(b.department);
        break;
      case 'joined':
        cmp = a.dateJoined.compareTo(b.dateJoined);
        break;
      default:
        cmp = 0;
    }
    return filter.sortAscending ? cmp : -cmp;
  });

  return filtered;
});

// Departments Provider
final departmentsProvider = FutureProvider<List<dynamic>>((ref) async {
  final repo = ref.watch(staffRepositoryProvider);
  return repo.getDepartments();
});

// Leave Requests Provider
class LeaveRequestsNotifier extends StateNotifier<AsyncValue<List<dynamic>>> {
  final StaffRepository _repo;

  LeaveRequestsNotifier(this._repo) : super(const AsyncValue.loading()) {
    fetchLeaves();
  }

  Future<void> fetchLeaves() async {
    state = const AsyncValue.loading();
    try {
      final leaves = await _repo.getLeaveRequests();
      state = AsyncValue.data(leaves);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> submitLeaveRequest(dynamic request) async {
    try {
      await _repo.submitLeaveRequest(request);
      fetchLeaves();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateLeaveStatus(
      String id, String status, String reviewerId) async {
    try {
      await _repo.updateLeaveStatus(id, status, reviewerId);
      fetchLeaves();
    } catch (e) {
      rethrow;
    }
  }
}

final leaveRequestsProvider =
    StateNotifierProvider<LeaveRequestsNotifier, AsyncValue<List<dynamic>>>(
        (ref) {
  return LeaveRequestsNotifier(ref.watch(staffRepositoryProvider));
});
