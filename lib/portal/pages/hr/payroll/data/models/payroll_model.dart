class PayrollModel {
  final String id;
  final String staffId;
  final String staffName;
  final String period;
  final double basicSalary;
  final double allowances;
  final double deductions;
  final double netSalary;
  final String status;
  final String? paymentDate;

  PayrollModel({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.period,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    required this.netSalary,
    required this.status,
    this.paymentDate,
  });

  factory PayrollModel.fromJson(Map<String, dynamic> json) {
    return PayrollModel(
      id: json['id'] as String? ?? '',
      staffId: json['staffId'] as String? ?? '',
      staffName: json['staffName'] as String? ?? '',
      period: json['period'] as String? ?? '',
      basicSalary: (json['basicSalary'] as num? ?? 0).toDouble(),
      allowances: (json['allowances'] as num? ?? 0).toDouble(),
      deductions: (json['deductions'] as num? ?? 0).toDouble(),
      netSalary: (json['netSalary'] as num? ?? 0).toDouble(),
      status: json['status'] as String? ?? 'Pending',
      paymentDate: json['paymentDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'staffId': staffId,
        'staffName': staffName,
        'period': period,
        'basicSalary': basicSalary,
        'allowances': allowances,
        'deductions': deductions,
        'netSalary': netSalary,
        'status': status,
        'paymentDate': paymentDate,
      };
}
