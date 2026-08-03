import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/timetable_model.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/room_model.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/period_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_timetable_data.dart';
import 'package:maya_flutter/core/network/mock_timetable_infrastructure_data.dart';

final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  return TimetableRepository();
});

class TimetableRepository {
  TimetableRepository();

  Future<List<Map<String, dynamic>>> _getRawData(
      String key, List<Map<String, dynamic>> mockSeed) async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(mockSeed));
      raw = prefs.getString(key);
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(String key, List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Future<List<TimetableSession>> getTimetable() async {
    try {
      final data = await _getRawData('timetable_sessions', mockTimetableList);
      return data.map((x) => TimetableSession.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<RoomModel>> getRooms() async {
    try {
      final data = await _getRawData('timetable_rooms', mockRoomsList);
      return data.map((x) => RoomModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<PeriodModel>> getPeriods() async {
    try {
      final data = await _getRawData('timetable_periods', mockPeriodsList);
      return data.map((x) => PeriodModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<bool> checkConflict(TimetableSession session) async {
    try {
      final sessions = await getTimetable();
      for (var existing in sessions) {
        if (existing.dayOfWeek == session.dayOfWeek) {
          // Simplistic overlap check based on time strings HH:mm
          if (existing.roomId == session.roomId ||
              existing.teacherId == session.teacherId ||
              existing.classId == session.classId) {
            if ((session.startTime.compareTo(existing.endTime) < 0) &&
                (session.endTime.compareTo(existing.startTime) > 0)) {
              return true;
            }
          }
        }
      }
      return false;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<TimetableSession> createSession(TimetableSession session) async {
    try {
      final isConflict = await checkConflict(session);
      if (isConflict) {
        throw const Failure(
            message:
                'Scheduling conflict detected (Room, Teacher, or Class is already booked).');
      }

      final data = await _getRawData('timetable_sessions', mockTimetableList);

      final newSession = session.toJson();
      newSession['id'] = 'TS-${DateTime.now().millisecondsSinceEpoch}';

      data.add(newSession);
      await _saveRawData('timetable_sessions', data);

      return TimetableSession.fromJson(newSession);
    } catch (e) {
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }
}
