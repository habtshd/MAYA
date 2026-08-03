import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/exams/data/models/exam_model.dart';
import 'package:maya_flutter/portal/admin/academics/exams/data/repositories/exam_repository.dart';

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepository();
});

final examsProvider = FutureProvider<List<ExamModel>>((ref) async {
  final repo = ref.watch(examRepositoryProvider);
  return repo.getExams();
});

final examSchedulesProvider =
    FutureProvider<List<ExamScheduleModel>>((ref) async {
  final repo = ref.watch(examRepositoryProvider);
  return repo.getSchedules();
});

class ExamNotifier extends StateNotifier<AsyncValue<void>> {
  final ExamRepository _repository;
  final Ref _ref;

  ExamNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> addExam(ExamModel exam) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addExam(exam);
      _ref.invalidate(examsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateExam(ExamModel exam) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateExam(exam);
      _ref.invalidate(examsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addSchedule(ExamScheduleModel schedule) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addSchedule(schedule);
      _ref.invalidate(examSchedulesProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final examActionProvider =
    StateNotifierProvider<ExamNotifier, AsyncValue<void>>((ref) {
  return ExamNotifier(ref.watch(examRepositoryProvider), ref);
});
