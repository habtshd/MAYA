import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/teachers/data/models/teacher_model.dart';
import 'package:maya_flutter/portal/admin/people/teachers/data/repositories/teacher_repository.dart';

class TeachersNotifier extends StateNotifier<AsyncValue<List<Teacher>>> {
  final TeacherRepository _repository;

  TeachersNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchTeachers();
  }

  Future<void> fetchTeachers() async {
    state = const AsyncValue.loading();
    try {
      final teachers = await _repository.getTeachers();
      state = AsyncValue.data(teachers);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTeacher(Map<String, dynamic> data) async {
    final prevState = state;
    state = const AsyncValue.loading();
    try {
      final newTeacher = await _repository.addTeacher(data);
      state = AsyncValue.data([newTeacher, ...?prevState.value]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final teachersProvider =
    StateNotifierProvider<TeachersNotifier, AsyncValue<List<Teacher>>>((ref) {
  final repository = ref.read(teacherRepositoryProvider);
  return TeachersNotifier(repository);
});

class TeacherDetailsState {
  final TeacherDetails? details;
  final bool isLoading;
  final String? error;

  TeacherDetailsState({this.details, this.isLoading = false, this.error});

  TeacherDetailsState copyWith(
      {TeacherDetails? details, bool? isLoading, String? error}) {
    return TeacherDetailsState(
      details: details ?? this.details,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TeacherDetailsNotifier extends StateNotifier<TeacherDetailsState> {
  final TeacherRepository _repository;

  TeacherDetailsNotifier(this._repository) : super(TeacherDetailsState());

  Future<void> fetchDetails(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final details = await _repository.getTeacherDetails(id);
      state = state.copyWith(details: details, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final teacherDetailsProvider = StateNotifierProvider.family<
    TeacherDetailsNotifier, TeacherDetailsState, String>((ref, id) {
  final repository = ref.read(teacherRepositoryProvider);
  final notifier = TeacherDetailsNotifier(repository);
  notifier.fetchDetails(id);
  return notifier;
});

class TeacherFilterState {
  final String searchQuery;
  final String? department;
  final String? gradeLevel;
  final String? subject;
  final String sortBy; // name, id, department, classes, load
  final bool sortAscending;

  TeacherFilterState({
    this.searchQuery = '',
    this.department,
    this.gradeLevel,
    this.subject,
    this.sortBy = 'name',
    this.sortAscending = true,
  });

  TeacherFilterState copyWith({
    String? searchQuery,
    String? department,
    String? gradeLevel,
    String? subject,
    String? sortBy,
    bool? sortAscending,
  }) {
    return TeacherFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      department: department ?? this.department,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      subject: subject ?? this.subject,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }
}

class TeacherFilterNotifier extends StateNotifier<TeacherFilterState> {
  TeacherFilterNotifier() : super(TeacherFilterState());

  void updateSearch(String query) => state = state.copyWith(searchQuery: query);
  void setDepartment(String? dept) => state = state.copyWith(department: dept);
  void setGradeLevel(String? grade) =>
      state = state.copyWith(gradeLevel: grade);
  void setSubject(String? subj) => state = state.copyWith(subject: subj);

  void toggleSort(String sortBy) {
    if (state.sortBy == sortBy) {
      state = state.copyWith(sortAscending: !state.sortAscending);
    } else {
      state = state.copyWith(sortBy: sortBy, sortAscending: true);
    }
  }

  void clearFilters() {
    state = TeacherFilterState(
      searchQuery: state.searchQuery,
      sortBy: state.sortBy,
      sortAscending: state.sortAscending,
    );
  }
}

final teacherFilterProvider =
    StateNotifierProvider<TeacherFilterNotifier, TeacherFilterState>((ref) {
  return TeacherFilterNotifier();
});

final filteredTeachersProvider = Provider<AsyncValue<List<Teacher>>>((ref) {
  final teachersAsync = ref.watch(teachersProvider);
  final filter = ref.watch(teacherFilterProvider);

  return teachersAsync.whenData((teachers) {
    var filtered = teachers.where((t) {
      final matchesSearch = filter.searchQuery.isEmpty ||
          t.fullName.toLowerCase().contains(filter.searchQuery.toLowerCase()) ||
          t.id.toLowerCase().contains(filter.searchQuery.toLowerCase());

      final matchesDept =
          filter.department == null || t.department == filter.department;
      final matchesGrade = filter.gradeLevel == null ||
          t.gradeLevels.contains(filter.gradeLevel);
      final matchesSubj =
          filter.subject == null || t.subjectsTaught.contains(filter.subject);

      return matchesSearch && matchesDept && matchesGrade && matchesSubj;
    }).toList();

    filtered.sort((a, b) {
      int comparison = 0;
      switch (filter.sortBy) {
        case 'name':
          comparison = a.fullName.compareTo(b.fullName);
          break;
        case 'id':
          comparison = a.id.compareTo(b.id);
          break;
        case 'department':
          comparison = a.department.compareTo(b.department);
          break;
        case 'classes':
          comparison = a.assignedClassesCount.compareTo(b.assignedClassesCount);
          break;
        case 'load':
          comparison = a.teachingLoadHours.compareTo(b.teachingLoadHours);
          break;
      }
      return filter.sortAscending ? comparison : -comparison;
    });

    return filtered;
  });
});
