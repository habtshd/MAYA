import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/pages/operations/visitors/data/models/visitor_model.dart';
import 'package:maya_flutter/core/network/mock_visitor_data.dart';

class VisitorRepository {
  static const String _visitorsKey = 'visitor_kiosk_data';

  Future<List<VisitorModel>> getVisitors() async {
    final data = await _getRawData();
    return data.map((e) => VisitorModel.fromJson(e)).toList();
  }

  Future<void> addVisitor(VisitorModel visitor) async {
    final data = await _getRawData();
    data.add(visitor.toJson());
    await _saveRawData(data);
  }

  Future<void> updateVisitor(VisitorModel visitor) async {
    final data = await _getRawData();
    final index = data.indexWhere((e) => e['id'] == visitor.id);
    if (index != -1) {
      data[index] = visitor.toJson();
      await _saveRawData(data);
    }
  }

  // --- Local Persistence Helpers ---
  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_visitorsKey);
    if (jsonStr == null) {
      final initialData = MockVisitorData.mockVisitors;
      await _saveRawData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_visitorsKey, jsonEncode(data));
  }
}
