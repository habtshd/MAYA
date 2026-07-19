class LoanModel {
  final String id;
  final String copyId;
  final String bookId;
  final String memberId; // Student/Teacher/Staff ID
  final String checkoutDate;
  final String dueDate;
  final String? returnDate;
  final int renewals;
  final String status; // Active, Returned, Overdue, Lost

  LoanModel({
    required this.id,
    required this.copyId,
    required this.bookId,
    required this.memberId,
    required this.checkoutDate,
    required this.dueDate,
    this.returnDate,
    this.renewals = 0,
    required this.status,
  });

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    return LoanModel(
      id: json['id'] as String,
      copyId: json['copyId'] as String,
      bookId: json['bookId'] as String,
      memberId: json['memberId'] as String,
      checkoutDate: json['checkoutDate'] as String,
      dueDate: json['dueDate'] as String,
      returnDate: json['returnDate'] as String?,
      renewals: json['renewals'] as int? ?? 0,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'copyId': copyId,
      'bookId': bookId,
      'memberId': memberId,
      'checkoutDate': checkoutDate,
      'dueDate': dueDate,
      'returnDate': returnDate,
      'renewals': renewals,
      'status': status,
    };
  }
}
