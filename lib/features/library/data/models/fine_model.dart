class FineModel {
  final String id;
  final String loanId;
  final String memberId;
  final double amount;
  final String reason; // Overdue, Damage, Lost
  final String status; // Unpaid, Paid, Waived
  final String dateIssued;
  final String? dateResolved;

  FineModel({
    required this.id,
    required this.loanId,
    required this.memberId,
    required this.amount,
    required this.reason,
    this.status = 'Unpaid',
    required this.dateIssued,
    this.dateResolved,
  });

  factory FineModel.fromJson(Map<String, dynamic> json) {
    return FineModel(
      id: json['id'] as String,
      loanId: json['loanId'] as String,
      memberId: json['memberId'] as String,
      amount: (json['amount'] as num).toDouble(),
      reason: json['reason'] as String,
      status: json['status'] as String? ?? 'Unpaid',
      dateIssued: json['dateIssued'] as String,
      dateResolved: json['dateResolved'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loanId': loanId,
      'memberId': memberId,
      'amount': amount,
      'reason': reason,
      'status': status,
      'dateIssued': dateIssued,
      'dateResolved': dateResolved,
    };
  }
}
