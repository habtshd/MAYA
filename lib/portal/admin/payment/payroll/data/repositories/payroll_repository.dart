import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/error/failure.dart';
import 'package:maya_flutter/portal/admin/payment/payroll/data/models/payroll_model.dart';
import 'package:maya_flutter/core/network/mock_payroll_data.dart';

final payrollRepositoryProvider = Provider<PayrollRepository>((ref) {
  return PayrollRepository();
});

class PayrollRepository {
  PayrollRepository();

  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('payroll_records');
    if (raw == null) {
      await prefs.setString('payroll_records', jsonEncode(mockPayrollData));
      raw = prefs.getString('payroll_records');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('payroll_records', jsonEncode(data));
  }

  Future<List<PayrollModel>> getPayrollRecords() async {
    try {
      final data = await _getRawData();
      return data.map((e) => PayrollModel.fromJson(e)).toList();
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  Future<void> updatePayrollStatus(String id, String status) async {
    try {
      final data = await _getRawData();
      final index = data.indexWhere((r) => r['id'] == id);
      if (index != -1) {
        data[index]['status'] = status;
        if (status == 'Paid') {
          data[index]['paymentDate'] =
              DateTime.now().toIso8601String().split('T').first;
        }
        await _saveRawData(data);
      }
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }
}
