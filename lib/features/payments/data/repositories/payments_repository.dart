import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/payment_model.dart';

class PaymentsRepository {
  final List<PaymentTransaction> _mockTransactions = [
    PaymentTransaction(
      id: 'TXN-001',
      invoiceNumber: 'INV-2026-001',
      studentId: 'STU-001',
      studentName: 'Alice Johnson',
      parentName: 'Michael Johnson',
      description: 'Term 1 Tuition Fee',
      amount: 1500.00,
      currency: 'USD',
      paymentMethod: 'Credit Card',
      paymentDate: DateTime.now().subtract(const Duration(days: 2)),
      dueDate: DateTime.now().add(const Duration(days: 10)),
      status: 'Paid',
    ),
    PaymentTransaction(
      id: 'TXN-002',
      invoiceNumber: 'INV-2026-002',
      studentId: 'STU-002',
      studentName: 'Bob Williams',
      parentName: 'Sarah Williams',
      description: 'Annual Library Fee',
      amount: 250.00,
      currency: 'USD',
      paymentMethod: 'Bank Transfer',
      paymentDate: DateTime.now().subtract(const Duration(days: 5)),
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Overdue',
    ),
    PaymentTransaction(
      id: 'TXN-003',
      invoiceNumber: 'INV-2026-003',
      studentId: 'STU-003',
      studentName: 'Charlie Brown',
      parentName: 'David Brown',
      description: 'Term 1 Tuition Fee',
      amount: 1500.00,
      currency: 'USD',
      paymentMethod: 'Pending',
      paymentDate: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 15)),
      status: 'Pending',
    ),
  ];

  Future<List<PaymentTransaction>> getTransactions({String? statusFilter, String? methodFilter}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    var results = List<PaymentTransaction>.from(_mockTransactions);
    if (statusFilter != null && statusFilter != 'All Statuses') {
      results = results.where((t) => t.status == statusFilter).toList();
    }
    if (methodFilter != null && methodFilter != 'All Methods') {
      results = results.where((t) => t.paymentMethod == methodFilter).toList();
    }
    return results;
  }

  Future<PaymentSummary> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const PaymentSummary(
      totalRevenue: 3250.00,
      totalPaid: 1500.00,
      totalPending: 1500.00,
      totalOverdue: 250.00,
      totalRefunded: 0.00,
    );
  }

  Future<PaymentAnalytics> getAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const PaymentAnalytics(
      revenueTrends: [
        RevenueTrend(period: 'Jan', amount: 45000),
        RevenueTrend(period: 'Feb', amount: 52000),
        RevenueTrend(period: 'Mar', amount: 48000),
        RevenueTrend(period: 'Apr', amount: 61000),
      ],
      methodDistribution: [
        MethodDistribution(method: 'Credit Card', percentage: 45),
        MethodDistribution(method: 'Bank Transfer', percentage: 35),
        MethodDistribution(method: 'Cash', percentage: 15),
        MethodDistribution(method: 'Mobile Money', percentage: 5),
      ],
    );
  }

  Future<PaymentTransaction> createInvoice(PaymentTransaction transaction) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _mockTransactions.insert(0, transaction);
    return transaction;
  }

  Future<void> updatePaymentStatus(String id, String newStatus, String? newMethod) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _mockTransactions.indexWhere((t) => t.id == id);
    if (index != -1) {
      _mockTransactions[index] = _mockTransactions[index].copyWith(
        status: newStatus,
        paymentMethod: newMethod ?? _mockTransactions[index].paymentMethod,
        paymentDate: newStatus == 'Paid' ? DateTime.now() : _mockTransactions[index].paymentDate,
      );
    }
  }
}

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsRepository();
});
