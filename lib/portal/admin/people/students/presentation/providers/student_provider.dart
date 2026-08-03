import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';
import 'package:maya_flutter/portal/admin/people/students/data/repositories/student_repository.dart';

class StudentsState {
  final bool isLoading;
  final List<Student> students;
  final String? error;

  StudentsState({this.isLoading = false, this.students = const [], this.error});

  StudentsState copyWith(
      {bool? isLoading, List<Student>? students, String? error}) {
    return StudentsState(
      isLoading: isLoading ?? this.isLoading,
      students: students ?? this.students,
      error: error,
    );
  }
}

class StudentsNotifier extends StateNotifier<StudentsState> {
  final StudentRepository _repo;

  StudentsNotifier(this._repo) : super(StudentsState()) {
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getStudents();
      state = state.copyWith(isLoading: false, students: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addStudent(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final newStudent = await _repo.createStudent(data);
      state = state.copyWith(
        isLoading: false,
        students: [newStudent, ...state.students],
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final studentsProvider =
    StateNotifierProvider<StudentsNotifier, StudentsState>((ref) {
  return StudentsNotifier(ref.watch(studentRepositoryProvider));
});

class StudentDetailsState {
  final bool isLoading;
  final StudentDetails? details;
  final String? error;

  StudentDetailsState({this.isLoading = false, this.details, this.error});

  StudentDetailsState copyWith(
      {bool? isLoading, StudentDetails? details, String? error}) {
    return StudentDetailsState(
      isLoading: isLoading ?? this.isLoading,
      details: details ?? this.details,
      error: error,
    );
  }
}

class StudentDetailsNotifier extends StateNotifier<StudentDetailsState> {
  final StudentRepository _repo;
  final String studentId;

  StudentDetailsNotifier(this._repo, this.studentId)
      : super(StudentDetailsState()) {
    fetchDetails();
  }

  Future<void> fetchDetails() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getStudentDetails(studentId);
      state = state.copyWith(isLoading: false, details: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final studentDetailsProvider = StateNotifierProvider.family<
    StudentDetailsNotifier, StudentDetailsState, String>((ref, id) {
  return StudentDetailsNotifier(ref.watch(studentRepositoryProvider), id);
});
