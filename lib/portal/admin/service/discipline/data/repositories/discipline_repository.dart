import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/admin/service/discipline/data/models/behavior_record_model.dart';
import 'package:maya_flutter/core/network/mock_discipline_data.dart';

class DisciplineRepository {
  static const String _recordsKey = 'discipline_records_data';

  Future<List<BehaviorRecordModel>> getRecords() async {
    final data = await _getRawData();
    return data.map((e) => BehaviorRecordModel.fromJson(e)).toList();
  }

  Future<List<BehaviorRecordModel>> getRecordsForStudent(
      String studentId) async {
    final data = await _getRawData();
    return data
        .map((e) => BehaviorRecordModel.fromJson(e))
        .where((r) => r.studentId == studentId)
        .toList();
  }

  Future<void> addRecord(BehaviorRecordModel record) async {
    final data = await _getRawData();
    data.add(record.toJson());
    await _saveRawData(data);
  }

  Future<void> updateRecord(BehaviorRecordModel record) async {
    final data = await _getRawData();
    final index = data.indexWhere((e) => e['id'] == record.id);
    if (index != -1) {
      data[index] = record.toJson();
      await _saveRawData(data);
    }
  }

  // --- Local Persistence Helpers ---
  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_recordsKey);
    if (jsonStr == null) {
      // Seed initial data
      final initialData = MockDisciplineData.mockRecords;
      await _saveRawData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recordsKey, jsonEncode(data));
  }
}
