import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/data/models/assignment_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_assignments_data.dart';

final assignmentRepositoryProvider = Provider<AssignmentRepository>((ref) {
  return AssignmentRepository();
});

class AssignmentRepository {
  AssignmentRepository();

  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('assignments');
    if (raw == null) {
      await prefs.setString('assignments', jsonEncode(mockAssignmentsList));
      raw = prefs.getString('assignments');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('assignments', jsonEncode(data));
  }

  Future<List<Assignment>> getAssignments(
      {String? statusFilter, String? categoryFilter}) async {
    try {
      final data = await _getRawData();
      List<Assignment> results =
          data.map((x) => Assignment.fromJson(x)).toList();

      if (statusFilter != null && statusFilter != 'All Statuses') {
        results = results.where((a) => a.status == statusFilter).toList();
      }
      if (categoryFilter != null && categoryFilter != 'All Categories') {
        results = results.where((a) => a.subject == categoryFilter).toList();
      }
      return results;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<AssignmentSummary> getSummary() async {
    try {
      final assignments = await getAssignments();
      int active = assignments
          .where((a) => a.status == 'Assigned' || a.status == 'In Progress')
          .length;
      int pending = assignments.where((a) => a.status == 'Draft').length;
      int overdue = assignments.where((a) => a.status == 'Overdue').length;
      int submitted = assignments.where((a) => a.status == 'Submitted').length;
      return AssignmentSummary(
        total: assignments.length,
        active: active,
        pending: pending,
        submitted: submitted,
        overdue: overdue,
      );
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<AssignmentAnalytics> getAnalytics() async {
    // Analytics is derived from persistence, but for simplicity of this demo,
    // we use a static fallback if assignments are empty.
    return const AssignmentAnalytics(
      completionRate: 85.5,
      avgCompletionDays: 3.2,
      submissionTrends: [
        MonthlyTrend(month: 'Jan', completed: 120, missed: 5),
        MonthlyTrend(month: 'Feb', completed: 135, missed: 8),
        MonthlyTrend(month: 'Mar', completed: 150, missed: 2),
        MonthlyTrend(month: 'Apr', completed: 110, missed: 15),
      ],
    );
  }

  Future<Assignment> createAssignment(Assignment assignment) async {
    try {
      final data = await _getRawData();
      final newAssignment =
          assignment.copyWith(id: 'A-${DateTime.now().millisecondsSinceEpoch}');
      data.add(newAssignment.toJson());
      await _saveRawData(data);
      return newAssignment;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateAssignmentStatus(String id, String newStatus) async {
    try {
      final data = await _getRawData();
      final index = data.indexWhere((a) => a['id'] == id);
      if (index != -1) {
        data[index]['status'] = newStatus;
        await _saveRawData(data);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> deleteAssignment(String id) async {
    try {
      final data = await _getRawData();
      data.removeWhere((a) => a['id'] == id);
      await _saveRawData(data);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
