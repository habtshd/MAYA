class SalariesModel {
  final double totalMonthlyPayroll;
  final int totalEmployeesPaid;
  final double averageSalary;
  final double pendingBonuses;
  final List<DepartmentSalary> departmentBreakdowns;
  final List<PayrollTransaction> recentTransactions;

  SalariesModel({
    required this.totalMonthlyPayroll,
    required this.totalEmployeesPaid,
    required this.averageSalary,
    required this.pendingBonuses,
    required this.departmentBreakdowns,
    required this.recentTransactions,
  });
}

class DepartmentSalary {
  final String departmentName;
  final double totalAmount;
  final int employeeCount;
  final double percentageOfTotal;

  DepartmentSalary({
    required this.departmentName,
    required this.totalAmount,
    required this.employeeCount,
    required this.percentageOfTotal,
  });
}

class PayrollTransaction {
  final String id;
  final String employeeName;
  final String role;
  final double amount;
  final DateTime date;
  final String status; // 'Processed', 'Pending', 'Failed'

  PayrollTransaction({
    required this.id,
    required this.employeeName,
    required this.role,
    required this.amount,
    required this.date,
    required this.status,
  });
}
