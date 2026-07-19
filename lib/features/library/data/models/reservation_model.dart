class ReservationModel {
  final String id;
  final String bookId;
  final String memberId;
  final String requestDate;
  final String status; // Pending, Available, Expired, Fulfilled, Cancelled
  final String? availableUntil;
  final int queuePosition;

  ReservationModel({
    required this.id,
    required this.bookId,
    required this.memberId,
    required this.requestDate,
    this.status = 'Pending',
    this.availableUntil,
    required this.queuePosition,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      memberId: json['memberId'] as String,
      requestDate: json['requestDate'] as String,
      status: json['status'] as String? ?? 'Pending',
      availableUntil: json['availableUntil'] as String?,
      queuePosition: json['queuePosition'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'memberId': memberId,
      'requestDate': requestDate,
      'status': status,
      'availableUntil': availableUntil,
      'queuePosition': queuePosition,
    };
  }
}
