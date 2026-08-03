import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/payment/data/models/salaries_model.dart';

final salariesProvider = FutureProvider<SalariesModel>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));

  return SalariesModel(
    totalMonthlyPayroll: 185400.00,
    totalEmployeesPaid: 42,
    averageSalary: 4414.28,
    pendingBonuses: 12500.00,
    departmentBreakdowns: [
      DepartmentSalary(
        departmentName: 'Teaching Staff',
        totalAmount: 115000.00,
        employeeCount: 28,
        percentageOfTotal: 0.62,
      ),
      DepartmentSalary(
        departmentName: 'Administration',
        totalAmount: 45000.00,
        employeeCount: 8,
        percentageOfTotal: 0.24,
      ),
      DepartmentSalary(
        departmentName: 'Support Staff',
        totalAmount: 25400.00,
        employeeCount: 6,
        percentageOfTotal: 0.14,
      ),
    ],
    recentTransactions: [
      PayrollTransaction(
        id: 'tx_101',
        employeeName: 'Sarah Connor',
        role: 'Senior Teacher',
        amount: 5200.00,
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: 'Processed',
      ),
      PayrollTransaction(
        id: 'tx_102',
        employeeName: 'John Smith',
        role: 'Principal',
        amount: 8500.00,
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: 'Processed',
      ),
      PayrollTransaction(
        id: 'tx_103',
        employeeName: 'Mike Johnson',
        role: 'Janitor',
        amount: 3200.00,
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: 'Processed',
      ),
      PayrollTransaction(
        id: 'tx_104',
        employeeName: 'Alice Turing',
        role: 'IT Administrator',
        amount: 4800.00,
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: 'Processed',
      ),
      PayrollTransaction(
        id: 'tx_105',
        employeeName: 'David Attenborough',
        role: 'Science Teacher',
        amount: 4900.00,
        date: DateTime.now(),
        status: 'Pending',
      ),
    ],
  );
});
