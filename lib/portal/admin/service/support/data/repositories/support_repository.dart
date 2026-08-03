import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/portal/admin/service/support/data/models/support_model.dart';
import 'package:maya_flutter/core/network/mock_support_data.dart';

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository();
});

class SupportRepository {
  SupportRepository();

  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('support_cases');
    if (raw == null) {
      await prefs.setString('support_cases', jsonEncode(mockSupportCases));
      raw = prefs.getString('support_cases');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('support_cases', jsonEncode(data));
  }

  Future<List<SupportCase>> getSupportCases({
    String? status,
    String? priority,
  }) async {
    try {
      final data = await _getRawData();
      var results = data.map((e) => SupportCase.fromJson(e)).toList();

      if (status != null && status != 'All Statuses') {
        results = results.where((c) => c.status == status).toList();
      }
      if (priority != null && priority != 'All Priorities') {
        results = results.where((c) => c.priority == priority).toList();
      }

      return results;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<SupportCase> createCase({
    required String studentName,
    required String studentId,
    required String grade,
    required String supportType,
    required String priority,
    required String description,
    required String assignedTo,
    DateTime? nextFollowUp,
  }) async {
    try {
      final data = await _getRawData();
      
      final newCase = {
        'id': 'SUP-${DateTime.now().millisecondsSinceEpoch}',
        'studentName': studentName,
        'studentId': studentId,
        'grade': grade,
        'supportType': supportType,
        'priority': priority,
        'status': 'New',
        'assignedTo': assignedTo,
        'description': description,
        'nextFollowUp': nextFollowUp?.toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
        'history': [],
        'referralSource': 'Manual Entry',
        'hasInterventionPlan': false,
      };
      
      data.add(newCase);
      await _saveRawData(data);
      
      return SupportCase.fromJson(newCase);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateCaseStatus(String id, String status) async {
    try {
      final data = await _getRawData();
      final index = data.indexWhere((c) => c['id'] == id);
      if (index != -1) {
        data[index]['status'] = status;
        await _saveRawData(data);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> addNote(String id, String content, String author) async {
    try {
      final data = await _getRawData();
      final index = data.indexWhere((c) => c['id'] == id);
      if (index != -1) {
        final List history = data[index]['history'] ?? [];
        history.add({
          'id': 'N-${DateTime.now().millisecondsSinceEpoch}',
          'content': content,
          'author': author,
          'createdAt': DateTime.now().toIso8601String(),
        });
        data[index]['history'] = history;
        await _saveRawData(data);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
