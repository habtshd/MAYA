import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/visitors/data/models/visitor_model.dart';
import 'package:maya_flutter/portal/admin/people/visitors/data/repositories/visitor_repository.dart';

final visitorRepositoryProvider = Provider<VisitorRepository>((ref) {
  return VisitorRepository();
});

final visitorsProvider = FutureProvider<List<VisitorModel>>((ref) async {
  final repo = ref.watch(visitorRepositoryProvider);
  return repo.getVisitors();
});

class VisitorNotifier extends StateNotifier<AsyncValue<void>> {
  final VisitorRepository _repository;
  final Ref _ref;

  VisitorNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> checkIn(VisitorModel visitor) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addVisitor(visitor);
      _ref.invalidate(visitorsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> checkOut(VisitorModel visitor) async {
    state = const AsyncValue.loading();
    try {
      final updated = visitor.copyWith(
        status: 'CheckedOut',
        checkOutTime: DateTime.now(),
      );
      await _repository.updateVisitor(updated);
      _ref.invalidate(visitorsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final visitorActionProvider =
    StateNotifierProvider<VisitorNotifier, AsyncValue<void>>((ref) {
  return VisitorNotifier(ref.watch(visitorRepositoryProvider), ref);
});
