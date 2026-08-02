import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/alumni/data/models/alumni_model.dart';
import 'package:maya_flutter/portal/admin/people/alumni/data/repositories/alumni_repository.dart';

final alumniRepositoryProvider = Provider<AlumniRepository>((ref) {
  return AlumniRepository();
});

final alumniListProvider = FutureProvider<List<AlumniModel>>((ref) async {
  final repo = ref.watch(alumniRepositoryProvider);
  return repo.getAlumni();
});

class AlumniNotifier extends StateNotifier<AsyncValue<void>> {
  final AlumniRepository _repository;
  final Ref _ref;

  AlumniNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> logDonation(AlumniModel alumni, double amount) async {
    state = const AsyncValue.loading();
    try {
      final updated =
          alumni.copyWith(totalDonations: alumni.totalDonations + amount);
      await _repository.updateAlumni(updated);
      _ref.invalidate(alumniListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final alumniActionProvider =
    StateNotifierProvider<AlumniNotifier, AsyncValue<void>>((ref) {
  return AlumniNotifier(ref.watch(alumniRepositoryProvider), ref);
});
