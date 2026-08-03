import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/discipline/data/models/behavior_record_model.dart';
import 'package:maya_flutter/portal/admin/service/discipline/data/repositories/discipline_repository.dart';

final disciplineRepositoryProvider = Provider<DisciplineRepository>((ref) {
  return DisciplineRepository();
});

final allDisciplineRecordsProvider =
    FutureProvider<List<BehaviorRecordModel>>((ref) async {
  final repo = ref.watch(disciplineRepositoryProvider);
  return repo.getRecords();
});

final studentDisciplineProvider =
    FutureProvider.family<List<BehaviorRecordModel>, String>(
        (ref, studentId) async {
  final repo = ref.watch(disciplineRepositoryProvider);
  return repo.getRecordsForStudent(studentId);
});

class DisciplineNotifier extends StateNotifier<AsyncValue<void>> {
  final DisciplineRepository _repository;
  final Ref _ref;

  DisciplineNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> addRecord(BehaviorRecordModel record) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addRecord(record);
      _ref.invalidate(allDisciplineRecordsProvider);
      _ref.invalidate(studentDisciplineProvider(record.studentId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateRecord(BehaviorRecordModel record) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateRecord(record);
      _ref.invalidate(allDisciplineRecordsProvider);
      _ref.invalidate(studentDisciplineProvider(record.studentId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final disciplineActionProvider =
    StateNotifierProvider<DisciplineNotifier, AsyncValue<void>>((ref) {
  return DisciplineNotifier(ref.watch(disciplineRepositoryProvider), ref);
});
