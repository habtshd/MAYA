import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/network/mock_payments_data.dart';
import 'package:maya_flutter/portal/admin/payment/payments/data/models/payment_model.dart';

class PaymentsRepository {
  PaymentsRepository();

  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString('payment_transactions');
    if (raw == null) {
      await prefs.setString(
          'payment_transactions', jsonEncode(mockPaymentTransactions));
      raw = prefs.getString('payment_transactions');
    }
    return (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('payment_transactions', jsonEncode(data));
  }

  Future<List<PaymentTransaction>> getTransactions({
    String? statusFilter,
    String? methodFilter,
  }) async {
    final data = await _getRawData();
    var results = data.map(_fromJson).toList();

    if (statusFilter != null && statusFilter != 'All Statuses') {
      results = results.where((t) => t.status == statusFilter).toList();
    }
    if (methodFilter != null && methodFilter != 'All Methods') {
      results = results.where((t) => t.paymentMethod == methodFilter).toList();
    }

    return results;
  }

  Future<PaymentSummary> getSummary() async {
    final data = await getTransactions();

    double totalRevenue = 0;
    double totalPaid = 0;
    double totalPending = 0;
    double totalOverdue = 0;
    double totalRefunded = 0;

    for (var t in data) {
      if (t.status == 'Paid') {
        totalPaid += t.amount;
        totalRevenue += t.amount;
      } else if (t.status == 'Pending') {
        totalPending += t.amount;
      } else if (t.status == 'Overdue') {
        totalOverdue += t.amount;
      } else if (t.status == 'Refunded') {
        totalRefunded += t.amount.abs();
      } else if (t.status == 'Partially Paid') {
        totalPaid += t.amount; // simplification
        totalRevenue += t.amount;
      }
    }

    return PaymentSummary(
      totalRevenue: totalRevenue,
      totalPaid: totalPaid,
      totalPending: totalPending,
      totalOverdue: totalOverdue,
      totalRefunded: totalRefunded,
    );
  }

  Future<PaymentAnalytics> getAnalytics() async {
    // Analytics are still computed locally as they're derived
    return const PaymentAnalytics(
      revenueTrends: [
        RevenueTrend(period: 'Jan', amount: 45000),
        RevenueTrend(period: 'Feb', amount: 52000),
        RevenueTrend(period: 'Mar', amount: 48000),
        RevenueTrend(period: 'Apr', amount: 61000),
        RevenueTrend(period: 'May', amount: 57000),
        RevenueTrend(period: 'Jun', amount: 72000),
        RevenueTrend(period: 'Jul', amount: 31500),
      ],
      methodDistribution: [
        MethodDistribution(method: 'Credit Card', percentage: 45),
        MethodDistribution(method: 'Bank Transfer', percentage: 35),
        MethodDistribution(method: 'Cash', percentage: 12),
        MethodDistribution(method: 'Mobile Money', percentage: 8),
      ],
    );
  }

  Future<PaymentTransaction> createInvoice(
      PaymentTransaction transaction) async {
    final data = await _getRawData();

    final newTx = _toJson(transaction);
    newTx['id'] = 'TXN-${DateTime.now().millisecondsSinceEpoch}';
    if (newTx['invoiceNumber'] == '') {
      newTx['invoiceNumber'] =
          'INV-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    }

    data.add(newTx);
    await _saveRawData(data);

    return _fromJson(newTx);
  }

  Future<void> updatePaymentStatus(
      String id, String newStatus, String? newMethod) async {
    final data = await _getRawData();
    final index = data.indexWhere((t) => t['id'] == id);

    if (index != -1) {
      data[index]['status'] = newStatus;
      if (newMethod != null) {
        data[index]['paymentMethod'] = newMethod;
      }
      if (newStatus == 'Paid') {
        data[index]['paymentDate'] =
            DateTime.now().toIso8601String().split('T').first;
      }
      await _saveRawData(data);
    }
  }

  PaymentTransaction _fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      parentName: json['parentName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      paymentMethod: json['paymentMethod'] as String? ?? '',
      paymentDate: json['paymentDate'] is String
          ? DateTime.tryParse(json['paymentDate']) ?? DateTime.now()
          : DateTime.now(),
      dueDate: json['dueDate'] is String
          ? DateTime.tryParse(json['dueDate']) ?? DateTime.now()
          : DateTime.now(),
      status: json['status'] as String? ?? 'Pending',
    );
  }

  Map<String, dynamic> _toJson(PaymentTransaction t) => {
        'invoiceNumber': t.invoiceNumber,
        'studentId': t.studentId,
        'studentName': t.studentName,
        'parentName': t.parentName,
        'description': t.description,
        'amount': t.amount,
        'currency': t.currency,
        'paymentMethod': t.paymentMethod,
        'paymentDate': t.paymentDate.toIso8601String().split('T').first,
        'dueDate': t.dueDate.toIso8601String().split('T').first,
        'status': t.status,
      };
}

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsRepository();
});
