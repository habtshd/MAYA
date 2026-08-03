import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/classes/data/models/class_model.dart';
import 'package:maya_flutter/core/network/mock_data.dart';

final classRepositoryProvider = Provider<ClassRepository>((ref) {
  return ClassRepository();
});

class ClassRepository {
  ClassRepository();

  Future<List<Map<String, dynamic>>> _getRawClasses() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('classes_data');
    if (raw == null) {
      await prefs.setString('classes_data', jsonEncode(mockClassesList));
      raw = prefs.getString('classes_data');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawClasses(List<Map<String, dynamic>> classes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('classes_data', jsonEncode(classes));
  }

  Future<List<ClassModel>> getClasses() async {
    final data = await _getRawClasses();
    return data.map((json) => ClassModelJson.fromJson(json)).toList();
  }

  Future<ClassModel> getClassById(String id) async {
    final data = await _getRawClasses();
    final classData = data.firstWhere((c) => c['id'] == id,
        orElse: () => throw Exception('Failed to load class'));
    return ClassModelJson.fromJson(classData);
  }

  Future<ClassModel> createClass(Map<String, dynamic> classData) async {
    final classes = await _getRawClasses();
    classData['id'] = 'CLS-${DateTime.now().millisecondsSinceEpoch}';
    classes.add(classData);
    await _saveRawClasses(classes);
    return ClassModelJson.fromJson(classData);
  }

  Future<void> updateClass(String id, Map<String, dynamic> classData) async {
    final classes = await _getRawClasses();
    final index = classes.indexWhere((c) => c['id'] == id);
    if (index != -1) {
      classes[index] = {...classes[index], ...classData};
      await _saveRawClasses(classes);
    } else {
      throw Exception('Failed to update class');
    }
  }

  Future<void> deleteClass(String id) async {
    final classes = await _getRawClasses();
    final index = classes.indexWhere((c) => c['id'] == id);
    if (index != -1) {
      classes.removeAt(index);
      await _saveRawClasses(classes);
    } else {
      throw Exception('Failed to delete class');
    }
  }
}
