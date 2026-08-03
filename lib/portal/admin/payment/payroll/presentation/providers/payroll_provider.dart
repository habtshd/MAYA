import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/payment/payroll/data/models/payroll_model.dart';
import 'package:maya_flutter/portal/admin/payment/payroll/data/repositories/payroll_repository.dart';

class PayrollState {
  final bool isLoading;
  final List<PayrollModel> records;
  final String? error;

  PayrollState({this.isLoading = false, this.records = const [], this.error});

  PayrollState copyWith(
      {bool? isLoading, List<PayrollModel>? records, String? error}) {
    return PayrollState(
      isLoading: isLoading ?? this.isLoading,
      records: records ?? this.records,
      error: error,
    );
  }
}

class PayrollNotifier extends StateNotifier<PayrollState> {
  final PayrollRepository _repo;

  PayrollNotifier(this._repo) : super(PayrollState()) {
    fetchRecords();
  }

  Future<void> fetchRecords() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final records = await _repo.getPayrollRecords();
      state = state.copyWith(isLoading: false, records: records);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      await _repo.updatePayrollStatus(id, status);
      final updated = state.records.map((r) {
        if (r.id == id) {
          return PayrollModel(
            id: r.id,
            staffId: r.staffId,
            staffName: r.staffName,
            period: r.period,
            basicSalary: r.basicSalary,
            allowances: r.allowances,
            deductions: r.deductions,
            netSalary: r.netSalary,
            status: status,
            paymentDate: status == 'Paid'
                ? DateTime.now().toIso8601String().split('T').first
                : r.paymentDate,
          );
        }
        return r;
      }).toList();
      state = state.copyWith(records: updated);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final payrollProvider =
    StateNotifierProvider<PayrollNotifier, PayrollState>((ref) {
  return PayrollNotifier(ref.watch(payrollRepositoryProvider));
});
