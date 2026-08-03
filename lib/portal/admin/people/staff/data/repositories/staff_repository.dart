import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/staff_model.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/department_model.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/leave_model.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/core/network/mock_staff_data.dart';

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  return StaffRepository();
});

class StaffRepository {
  StaffRepository();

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

  Future<List<StaffModel>> getStaffList() async {
    try {
      final data = await _getRawData('staff_list', mockStaffList);
      return data.map((x) => StaffModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<StaffModel> createStaff(StaffModel staff) async {
    try {
      final data = await _getRawData('staff_list', mockStaffList);

      final newStaff = staff.toJson();
      newStaff['id'] = 'STF-${DateTime.now().millisecondsSinceEpoch}';

      data.add(newStaff);
      await _saveRawData('staff_list', data);

      return StaffModel.fromJson(newStaff);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<DepartmentModel>> getDepartments() async {
    try {
      final data = await _getRawData('staff_departments', mockDepartmentsList);
      return data.map((x) => DepartmentModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<List<LeaveRequestModel>> getLeaveRequests() async {
    try {
      final data =
          await _getRawData('staff_leave_requests', mockLeaveRequestsList);
      return data.map((x) => LeaveRequestModel.fromJson(x)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<LeaveRequestModel> submitLeaveRequest(
      LeaveRequestModel request) async {
    try {
      final data =
          await _getRawData('staff_leave_requests', mockLeaveRequestsList);

      final newRequest = request.toJson();
      newRequest['id'] = 'L-${DateTime.now().millisecondsSinceEpoch}';
      newRequest['status'] = 'Pending';

      data.add(newRequest);
      await _saveRawData('staff_leave_requests', data);

      return LeaveRequestModel.fromJson(newRequest);
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updateLeaveStatus(
      String id, String status, String reviewerId) async {
    try {
      final data =
          await _getRawData('staff_leave_requests', mockLeaveRequestsList);
      final index = data.indexWhere((r) => r['id'] == id);
      if (index != -1) {
        data[index]['status'] = status;
        data[index]['reviewerId'] = reviewerId;
        await _saveRawData('staff_leave_requests', data);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
