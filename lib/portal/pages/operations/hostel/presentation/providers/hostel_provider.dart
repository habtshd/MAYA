import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/data/models/hostel_model.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/data/repositories/hostel_repository.dart';

final hostelRepositoryProvider = Provider<HostelRepository>((ref) {
  return HostelRepository();
});

final hostelsProvider = FutureProvider<List<HostelModel>>((ref) async {
  final repo = ref.watch(hostelRepositoryProvider);
  return repo.getHostels();
});

final roomsProvider = FutureProvider<List<RoomModel>>((ref) async {
  final repo = ref.watch(hostelRepositoryProvider);
  return repo.getRooms();
});

class HostelNotifier extends StateNotifier<AsyncValue<void>> {
  final HostelRepository _repository;
  final Ref _ref;

  HostelNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  Future<void> addHostel(HostelModel hostel) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addHostel(hostel);
      _ref.invalidate(hostelsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addRoom(RoomModel room) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addRoom(room);
      _ref.invalidate(roomsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> assignStudentToRoom(String roomId, String studentId) async {
    state = const AsyncValue.loading();
    try {
      final rooms = await _repository.getRooms();
      final room = rooms.firstWhere((r) => r.id == roomId);
      
      if (room.currentOccupants.length >= room.capacity) {
        throw Exception('Room is full');
      }
      
      if (!room.currentOccupants.contains(studentId)) {
        final updatedOccupants = List<String>.from(room.currentOccupants)..add(studentId);
        final updatedRoom = room.copyWith(currentOccupants: updatedOccupants);
        await _repository.updateRoom(updatedRoom);
        _ref.invalidate(roomsProvider);
      }
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> removeStudentFromRoom(String roomId, String studentId) async {
    state = const AsyncValue.loading();
    try {
      final rooms = await _repository.getRooms();
      final room = rooms.firstWhere((r) => r.id == roomId);
      
      if (room.currentOccupants.contains(studentId)) {
        final updatedOccupants = List<String>.from(room.currentOccupants)..remove(studentId);
        final updatedRoom = room.copyWith(currentOccupants: updatedOccupants);
        await _repository.updateRoom(updatedRoom);
        _ref.invalidate(roomsProvider);
      }
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final hostelActionProvider = StateNotifierProvider<HostelNotifier, AsyncValue<void>>((ref) {
  return HostelNotifier(ref.watch(hostelRepositoryProvider), ref);
});
