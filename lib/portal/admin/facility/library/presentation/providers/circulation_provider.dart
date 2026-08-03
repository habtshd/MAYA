import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/loan_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/repositories/library_repository.dart';

final circulationProvider =
    StateNotifierProvider<CirculationNotifier, AsyncValue<List<LoanModel>>>(
        (ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return CirculationNotifier(repo);
});

class CirculationNotifier extends StateNotifier<AsyncValue<List<LoanModel>>> {
  final LibraryRepository _repository;

  CirculationNotifier(this._repository) : super(const AsyncValue.loading());

  Future<void> checkoutCopy(String copyId, String memberId) async {
    try {
      final newLoan = await _repository.checkoutCopy(copyId, memberId);
      state.whenData((loans) {
        state = AsyncValue.data([...loans, newLoan]);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> returnCopy(String copyId) async {
    try {
      final returnedLoan = await _repository.returnCopy(copyId);
      state.whenData((loans) {
        final updatedLoans = loans.map((l) {
          if (l.id == returnedLoan.id) {
            return returnedLoan;
          }
          return l;
        }).toList();
        state = AsyncValue.data(updatedLoans);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
