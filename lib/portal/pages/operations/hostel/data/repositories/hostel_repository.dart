import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/data/models/hostel_model.dart';
import 'package:maya_flutter/core/network/mock_hostel_data.dart';

class HostelRepository {
  static const String _hostelsKey = 'hostels_data';
  static const String _roomsKey = 'hostels_rooms_data';

  Future<List<HostelModel>> getHostels() async {
    final data = await _getRawHostelData();
    return data.map((e) => HostelModel.fromJson(e)).toList();
  }

  Future<List<RoomModel>> getRooms() async {
    final data = await _getRawRoomData();
    return data.map((e) => RoomModel.fromJson(e)).toList();
  }

  Future<void> addHostel(HostelModel hostel) async {
    final data = await _getRawHostelData();
    data.add(hostel.toJson());
    await _saveRawHostelData(data);
  }

  Future<void> updateHostel(HostelModel hostel) async {
    final data = await _getRawHostelData();
    final index = data.indexWhere((e) => e['id'] == hostel.id);
    if (index != -1) {
      data[index] = hostel.toJson();
      await _saveRawHostelData(data);
    }
  }

  Future<void> addRoom(RoomModel room) async {
    final data = await _getRawRoomData();
    data.add(room.toJson());
    await _saveRawRoomData(data);
  }

  Future<void> updateRoom(RoomModel room) async {
    final data = await _getRawRoomData();
    final index = data.indexWhere((e) => e['id'] == room.id);
    if (index != -1) {
      data[index] = room.toJson();
      await _saveRawRoomData(data);
    }
  }

  // --- Local Persistence Helpers ---
  Future<List<Map<String, dynamic>>> _getRawHostelData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_hostelsKey);
    if (jsonStr == null) {
      // Seed initial data
      final initialData = MockHostelData.mockHostels;
      await _saveRawHostelData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawHostelData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_hostelsKey, jsonEncode(data));
  }

  Future<List<Map<String, dynamic>>> _getRawRoomData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_roomsKey);
    if (jsonStr == null) {
      // Seed initial data
      final initialData = MockHostelData.mockRooms;
      await _saveRawRoomData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawRoomData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roomsKey, jsonEncode(data));
  }
}
