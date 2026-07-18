import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../students/presentation/providers/student_provider.dart';
import '../../../teachers/presentation/providers/teacher_provider.dart';
import '../../data/models/class_model.dart';

final classesProvider =
    StateNotifierProvider<ClassesNotifier, AsyncValue<List<ClassModel>>>((ref) {
  return ClassesNotifier(ref);
});

class ClassesNotifier extends StateNotifier<AsyncValue<List<ClassModel>>> {
  final Ref ref;
  List<ClassModel> _derivedClasses = [];
  final List<ClassModel> _addedClasses = [];

  ClassesNotifier(this.ref) : super(const AsyncValue.loading()) {
    // Listen to changes in dependencies to regenerate derived classes
    ref.listen(studentsProvider, (_, __) => _deriveClasses());
    ref.listen(teachersProvider, (_, __) => _deriveClasses());
    _deriveClasses();
  }

  void _deriveClasses() {
    final studentsState = ref.read(studentsProvider);
    final teachersState = ref.read(teachersProvider);

    if (teachersState.value == null) {
      return;
    }

    final Map<String, ClassModel> classesMap = {};

    // First, derive classes from students
    for (final student in studentsState.students) {
      final grade = student.grade;
      final sectionChar = student.section;
      final className = grade.contains('Years')
          ? '$grade $sectionChar'
          : 'Grade $grade$sectionChar';

      String academicSection = 'Primary';
      if (grade.contains('Early')) {
        academicSection = 'Early Years';
      } else {
        final gNum = int.tryParse(grade);
        if (gNum != null) {
          if (gNum <= 5) {
            academicSection = 'Primary';
          } else if (gNum <= 8)
            academicSection = 'Middle School';
          else
            academicSection = 'High School';
        }
      }

      if (!classesMap.containsKey(className)) {
        classesMap[className] = ClassModel(
          id: 'C-${className.hashCode.abs()}',
          className: className,
          classCode: 'G$grade-$sectionChar-2026',
          gradeLevel: grade.contains('Years') ? grade : 'Grade $grade',
          section: academicSection,
          academicYear: student.academicYear,
          teachers: [],
          studentCount: 0,
          capacity: 30,
          room: student.homeroom,
          subjects: [],
        );
      }

      final existing = classesMap[className]!;
      classesMap[className] = ClassModel(
        id: existing.id,
        className: existing.className,
        classCode: existing.classCode,
        gradeLevel: existing.gradeLevel,
        section: existing.section,
        academicYear: existing.academicYear,
        teachers: existing.teachers,
        studentCount: existing.studentCount + 1,
        capacity: existing.capacity,
        room: existing.room,
        subjects: existing.subjects,
      );
    }

    // Second, assign teachers and subjects to derived classes
    for (final teacher in teachersState.value!) {
      for (final classKey in classesMap.keys) {
        final existingClass = classesMap[classKey]!;

        bool matchesGrade = false;
        for (final g in teacher.gradeLevels) {
          if (existingClass.gradeLevel.contains(g)) {
            matchesGrade = true;
            break;
          }
        }

        if (matchesGrade &&
            (teacher.id.hashCode ^ existingClass.id.hashCode) % 2 == 0) {
          final teacherExists =
              existingClass.teachers.any((t) => t.id == teacher.id);
          List<ClassTeacherInfo> updatedTeachers =
              List.from(existingClass.teachers);
          if (!teacherExists) {
            updatedTeachers.add(ClassTeacherInfo(
              id: teacher.id,
              name: teacher.fullName,
              role: 'Teacher',
              avatarUrl: teacher.avatarUrl,
            ));
          }

          List<String> updatedSubjects = List.from(existingClass.subjects);
          for (final subject in teacher.subjectsTaught) {
            if (!updatedSubjects.contains(subject)) {
              updatedSubjects.add(subject);
            }
          }

          classesMap[classKey] = ClassModel(
            id: existingClass.id,
            className: existingClass.className,
            classCode: existingClass.classCode,
            gradeLevel: existingClass.gradeLevel,
            section: existingClass.section,
            academicYear: existingClass.academicYear,
            teachers: updatedTeachers,
            studentCount: existingClass.studentCount,
            capacity: existingClass.capacity,
            room: existingClass.room,
            subjects: updatedSubjects,
          );
        }
      }
    }

    _derivedClasses = classesMap.values.toList();
    _updateState();
  }

  void _updateState() {
    final combined = [..._derivedClasses, ..._addedClasses];
    combined.sort((a, b) => a.className.compareTo(b.className));
    state = AsyncValue.data(combined);
  }

  Future<void> addClass(ClassModel newClass) async {
    state = const AsyncValue.loading();
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));
    _addedClasses.add(newClass);
    _updateState();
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
