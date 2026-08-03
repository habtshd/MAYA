import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/parents/data/models/parent_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_data.dart';

final parentRepositoryProvider = Provider<ParentRepository>((ref) {
  return ParentRepository();
});

class ParentRepository {
  ParentRepository();

  Future<List<Map<String, dynamic>>> _getRawParents() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('parents_data');
    if (raw == null) {
      // Derive initial parents from mock students
      final List<Map<String, dynamic>> parentsList = [];
      final Map<String, Map<String, dynamic>> parentsMap = {};

      for (final student in mockStudentsList) {
        final guardians = student['guardians'] as List<dynamic>? ?? [];
        for (final guardian in guardians) {
          final key = guardian['email'] as String? ??
              guardian['name'] as String? ??
              'unknown';

          final connectedStudent = {
            "studentId": student['id'],
            "fullName": student['fullName'],
            "grade": student['grade'],
            "className": student['section'],
          };

          if (parentsMap.containsKey(key)) {
            final existing = parentsMap[key]!;
            (existing['connectedStudents'] as List).add(connectedStudent);
            if (guardian['isEmergencyContact'] == true) {
              existing['isEmergencyContact'] = true;
            }
          } else {
            parentsMap[key] = {
              "id": "P-${key.hashCode.abs()}",
              "fullName": guardian['name'] ?? '',
              "relation": guardian['relation'] ?? 'Parent',
              "email": guardian['email'] ?? '',
              "phone": guardian['phone'] ?? '',
              "communicationPreference": "Email",
              "isEmergencyContact": guardian['isEmergencyContact'] ?? false,
              "connectedStudents": [connectedStudent],
            };
          }
        }
      }
      parentsList.addAll(parentsMap.values);
      await prefs.setString('parents_data', jsonEncode(parentsList));
      raw = prefs.getString('parents_data');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawParents(List<Map<String, dynamic>> parents) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('parents_data', jsonEncode(parents));
  }

  Future<List<ParentModel>> getParents() async {
    try {
      final data = await _getRawParents();
      return data.map((x) => ParentModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<ParentModel> createParent(ParentModel parent) async {
    try {
      final parents = await _getRawParents();

      final newParentData = parent.toJson();
      newParentData['id'] = 'P-${DateTime.now().millisecondsSinceEpoch}';

      parents.add(newParentData);
      await _saveRawParents(parents);

      return ParentModel.fromJson(newParentData);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateParent(String id, Map<String, dynamic> data) async {
    try {
      final parents = await _getRawParents();
      final index = parents.indexWhere((p) => p['id'] == id);
      if (index != -1) {
        parents[index] = {...parents[index], ...data};
        await _saveRawParents(parents);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
