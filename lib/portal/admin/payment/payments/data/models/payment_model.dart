class PaymentTransaction {
  final String id;
  final String invoiceNumber;
  final String studentId;
  final String studentName;
  final String parentName;
  final String description;
  final double amount;
  final String currency;
  final String paymentMethod;
  final DateTime paymentDate;
  final DateTime dueDate;
  final String status; // Paid, Pending, Failed, Overdue, Partially Paid, Refunded, Cancelled
  final String organizationId;

  const PaymentTransaction({
    required this.id,
    required this.invoiceNumber,
    required this.studentId,
    required this.studentName,
    required this.parentName,
    required this.description,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.paymentDate,
    required this.dueDate,
    required this.status,
    this.organizationId = 'org-maya-default',
  });

  PaymentTransaction copyWith({
    String? id,
    String? invoiceNumber,
    String? studentId,
    String? studentName,
    String? parentName,
    String? description,
    double? amount,
    String? currency,
    String? paymentMethod,
    DateTime? paymentDate,
    DateTime? dueDate,
    String? status,
    String? organizationId,
  }) {
    return PaymentTransaction(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      parentName: parentName ?? this.parentName,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentDate: paymentDate ?? this.paymentDate,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      organizationId: organizationId ?? this.organizationId,
    );
  }
}

class PaymentSummary {
  final double totalRevenue;
  final double totalPaid;
  final double totalPending;
  final double totalOverdue;
  final double totalRefunded;

  const PaymentSummary({
    required this.totalRevenue,
    required this.totalPaid,
    required this.totalPending,
    required this.totalOverdue,
    required this.totalRefunded,
  });
}

class PaymentAnalytics {
  final List<RevenueTrend> revenueTrends;
  final List<MethodDistribution> methodDistribution;

  const PaymentAnalytics({
    required this.revenueTrends,
    required this.methodDistribution,
  });
}

class RevenueTrend {
  final String period;
  final double amount;

  const RevenueTrend({required this.period, required this.amount});
}

class MethodDistribution {
  final String method;
  final double percentage;
  
  const MethodDistribution({required this.method, required this.percentage});
}
