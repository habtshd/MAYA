import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/pages/admin/people/alumni/data/models/alumni_model.dart';
import 'package:maya_flutter/core/network/mock_alumni_data.dart';

class AlumniRepository {
  static const String _alumniKey = 'alumni_directory_data';

  Future<List<AlumniModel>> getAlumni() async {
    final data = await _getRawData();
    return data.map((e) => AlumniModel.fromJson(e)).toList();
  }

  Future<void> addAlumni(AlumniModel alumni) async {
    final data = await _getRawData();
    data.add(alumni.toJson());
    await _saveRawData(data);
  }

  Future<void> updateAlumni(AlumniModel alumni) async {
    final data = await _getRawData();
    final index = data.indexWhere((e) => e['id'] == alumni.id);
    if (index != -1) {
      data[index] = alumni.toJson();
      await _saveRawData(data);
    }
  }

  // --- Local Persistence Helpers ---
  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_alumniKey);
    if (jsonStr == null) {
      final initialData = MockAlumniData.mockAlumni;
      await _saveRawData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_alumniKey, jsonEncode(data));
  }
}
