import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/models/reservation_model.dart';
import 'package:maya_flutter/portal/admin/facility/library/data/repositories/library_repository.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';

final reservationProvider = StateNotifierProvider<ReservationNotifier,
    AsyncValue<List<ReservationModel>>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  final user = ref.watch(authProvider).user;
  return ReservationNotifier(repo, user?.id ?? '');
});

class ReservationNotifier
    extends StateNotifier<AsyncValue<List<ReservationModel>>> {
  final LibraryRepository _repository;
  final String _memberId;

  ReservationNotifier(this._repository, this._memberId)
      : super(const AsyncValue.loading()) {
    if (_memberId.isNotEmpty) {
      _loadReservations();
    }
  }

  Future<void> _loadReservations() async {
    try {
      final reservations = await _repository.getActiveReservations(_memberId);
      state = AsyncValue.data(reservations);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> reserveBook(String bookId) async {
    if (_memberId.isEmpty) return;
    try {
      final newReservation = await _repository.reserveBook(bookId, _memberId);
      state.whenData((reservations) {
        state = AsyncValue.data([...reservations, newReservation]);
      });
    } catch (e) {
      // In a real app we might want to propagate this error back to the UI explicitly
      debugPrint('Error reserving book: $e');
    }
  }
}
