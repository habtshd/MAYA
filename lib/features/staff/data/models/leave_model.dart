class LeaveRequestModel {
  final String id;
  final String staffId;
  final String staffName;
  final String type; // Sick, Vacation, Maternity, Unpaid
  final String startDate; // ISO-8601
  final String endDate; // ISO-8601
  final String status; // Pending, Approved, Rejected
  final String reason;
  final String reviewerId;

  LeaveRequestModel({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.reason,
    required this.reviewerId,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: json['id'] as String? ?? '',
      staffId: json['staffId'] as String? ?? '',
      staffName: json['staffName'] as String? ?? '',
      type: json['type'] as String? ?? 'Vacation',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending',
      reason: json['reason'] as String? ?? '',
      reviewerId: json['reviewerId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'staffId': staffId,
      'staffName': staffName,
      'type': type,
      'startDate': startDate,
      'endDate': endDate,
      'status': status,
      'reason': reason,
      'reviewerId': reviewerId,
    };
  }
}
