import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/classes/data/models/class_model.dart';
import 'package:maya_flutter/portal/admin/academics/classes/data/repositories/class_repository.dart';

final classesProvider =
    StateNotifierProvider<ClassesNotifier, AsyncValue<List<ClassModel>>>((ref) {
  final repository = ref.watch(classRepositoryProvider);
  return ClassesNotifier(repository);
});

class ClassesNotifier extends StateNotifier<AsyncValue<List<ClassModel>>> {
  final ClassRepository _repository;

  ClassesNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchClasses();
  }

  Future<void> fetchClasses() async {
    state = const AsyncValue.loading();
    try {
      final classes = await _repository.getClasses();
      state = AsyncValue.data(classes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addClass(ClassModel newClass) async {
    final prevState = state;
    state = const AsyncValue.loading();
    try {
      final createdClass = await _repository.createClass(newClass.toJson());
      state = AsyncValue.data([...?prevState.value, createdClass]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

class ClassFilterState {
  final String searchQuery;
  final String? academicYear;
  final String? grade;
  final String? section;

  ClassFilterState({
    this.searchQuery = '',
    this.academicYear,
    this.grade,
    this.section,
  });

  ClassFilterState copyWith({
    String? searchQuery,
    String? academicYear,
    String? grade,
    String? section,
  }) {
    return ClassFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      academicYear:
          academicYear, // null clears filter if not handled explicitly
      grade: grade,
      section: section,
    );
  }
}

class ClassFilterNotifier extends StateNotifier<ClassFilterState> {
  ClassFilterNotifier() : super(ClassFilterState());

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);
  void setAcademicYear(String? year) => state = ClassFilterState(
        searchQuery: state.searchQuery,
        academicYear: year,
        grade: state.grade,
        section: state.section,
      );
  void setGrade(String? grade) => state = ClassFilterState(
        searchQuery: state.searchQuery,
        academicYear: state.academicYear,
        grade: grade,
        section: state.section,
      );
  void setSection(String? section) => state = ClassFilterState(
        searchQuery: state.searchQuery,
        academicYear: state.academicYear,
        grade: state.grade,
        section: section,
      );
  void clearFilters() => state = ClassFilterState();
}

final classFilterProvider =
    StateNotifierProvider<ClassFilterNotifier, ClassFilterState>((ref) {
  return ClassFilterNotifier();
});

final filteredClassesProvider = Provider<List<ClassModel>>((ref) {
  final classesAsync = ref.watch(classesProvider);
  final filter = ref.watch(classFilterProvider);

  return classesAsync.maybeWhen(
    data: (classes) => classes.where((c) {
      // Academic Year
      if (filter.academicYear != null &&
          c.academicYear != filter.academicYear) {
        return false;
      }
      // Grade
      if (filter.grade != null && c.gradeLevel != filter.grade) {
        return false;
      }
      // Section
      if (filter.section != null && c.section != filter.section) {
        return false;
      }
      // Search Query
      if (filter.searchQuery.isNotEmpty) {
        final q = filter.searchQuery.toLowerCase();
        final matchClass = c.className.toLowerCase().contains(q);
        final matchCode = c.classCode.toLowerCase().contains(q);
        final matchRoom = c.room.toLowerCase().contains(q);
        final matchTeacher =
            c.teachers.any((t) => t.name.toLowerCase().contains(q));
        final matchSubject = c.subjects.any((s) => s.toLowerCase().contains(q));
        if (!matchClass &&
            !matchCode &&
            !matchRoom &&
            !matchTeacher &&
            !matchSubject) {
          return false;
        }
      }
      return true;
    }).toList(),
    orElse: () => [],
  );
});
