import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/timetable_model.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/repositories/timetable_repository.dart';

class TimetableState {
  final bool isLoading;
  final List<TimetableSession> sessions;
  final String? error;

  TimetableState(
      {this.isLoading = false, this.sessions = const [], this.error});

  TimetableState copyWith(
      {bool? isLoading, List<TimetableSession>? sessions, String? error}) {
    return TimetableState(
      isLoading: isLoading ?? this.isLoading,
      sessions: sessions ?? this.sessions,
      error: error,
    );
  }
}

class TimetableNotifier extends StateNotifier<TimetableState> {
  final TimetableRepository _repo;

  TimetableNotifier(this._repo) : super(TimetableState()) {
    fetchTimetable();
  }

  Future<void> fetchTimetable() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _repo.getTimetable();
      state = state.copyWith(isLoading: false, sessions: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Conflict Detection Logic
  List<String> checkConflicts(TimetableSession newSession) {
    final conflicts = <String>[];

    // Skip checking breaks without teacher/room
    if (newSession.type == 'Break') return conflicts;

    final newStart = _timeToMinutes(newSession.startTime);
    final newEnd = _timeToMinutes(newSession.endTime);

    for (var existing in state.sessions) {
      if (existing.dayOfWeek != newSession.dayOfWeek) continue;
      if (existing.id == newSession.id) continue; // skip self if updating

      final existingStart = _timeToMinutes(existing.startTime);
      final existingEnd = _timeToMinutes(existing.endTime);

      // Check for time overlap
      bool overlaps = (newStart < existingEnd && newEnd > existingStart);

      if (overlaps) {
        if (existing.teacherId == newSession.teacherId &&
            existing.teacherId.isNotEmpty) {
          conflicts.add(
              'Teacher double-booked: Teacher ${existing.teacherId} is already teaching ${existing.classId} at this time.');
        }
        if (existing.roomId == newSession.roomId &&
            existing.roomId.isNotEmpty) {
          conflicts.add(
              'Room double-booked: Room ${existing.roomId} is already used for ${existing.classId} at this time.');
        }
        if (existing.classId == newSession.classId &&
            existing.classId.isNotEmpty) {
          conflicts.add(
              'Class double-booked: Class ${existing.classId} already has ${existing.subjectId} at this time.');
        }
      }
    }

    return conflicts;
  }

  int _timeToMinutes(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return 0;
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  Future<bool> addSession(TimetableSession session) async {
    final conflicts = checkConflicts(session);
    if (conflicts.isNotEmpty) {
      throw Exception(conflicts.join('\n'));
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final newSession = await _repo.createSession(session);
      state = state.copyWith(
        isLoading: false,
        sessions: [...state.sessions, newSession],
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final timetableProvider =
    StateNotifierProvider<TimetableNotifier, TimetableState>((ref) {
  return TimetableNotifier(ref.watch(timetableRepositoryProvider));
});

// View mode (Class, Teacher, Room)
final timetableViewModeProvider = StateProvider<String>((ref) => 'Class');
// Selected Entity (e.g. 'Grade 6A' or 'TCH-001')
final timetableSelectedEntityProvider =
    StateProvider<String>((ref) => 'Grade 6A');

// Filtered sessions based on view mode and entity
final filteredTimetableProvider = Provider<List<TimetableSession>>((ref) {
  final sessions = ref.watch(timetableProvider).sessions;
  final viewMode = ref.watch(timetableViewModeProvider);
  final selectedEntity = ref.watch(timetableSelectedEntityProvider);

  if (selectedEntity.isEmpty) return [];

  return sessions.where((s) {
    switch (viewMode) {
      case 'Class':
        return s.classId == selectedEntity;
      case 'Teacher':
        return s.teacherId == selectedEntity;
      case 'Room':
        return s.roomId == selectedEntity;
      default:
        return false;
    }
  }).toList();
});

// Rooms Provider
final timetableRoomsProvider = FutureProvider<List<dynamic>>((ref) async {
  final repo = ref.watch(timetableRepositoryProvider);
  return repo.getRooms();
});

// Periods Provider
final timetablePeriodsProvider = FutureProvider<List<dynamic>>((ref) async {
  final repo = ref.watch(timetableRepositoryProvider);
  return repo.getPeriods();
});
