class CopyModel {
  final String id;
  final String bookId;
  final String barcode;
  final String accessionNumber;
  final String status; // Available, On Loan, Reserved, Lost, Damaged, Under Repair, Withdrawn
  final String location;
  final String shelf;
  final String condition; // New, Good, Fair, Poor
  final String acquisitionDate;
  final double purchasePrice;
  final String source;

  CopyModel({
    required this.id,
    required this.bookId,
    required this.barcode,
    required this.accessionNumber,
    this.status = 'Available',
    required this.location,
    required this.shelf,
    this.condition = 'Good',
    required this.acquisitionDate,
    required this.purchasePrice,
    required this.source,
  });

  factory CopyModel.fromJson(Map<String, dynamic> json) {
    return CopyModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      barcode: json['barcode'] as String,
      accessionNumber: json['accessionNumber'] as String,
      status: json['status'] as String? ?? 'Available',
      location: json['location'] as String,
      shelf: json['shelf'] as String,
      condition: json['condition'] as String? ?? 'Good',
      acquisitionDate: json['acquisitionDate'] as String,
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      source: json['source'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'barcode': barcode,
      'accessionNumber': accessionNumber,
      'status': status,
      'location': location,
      'shelf': shelf,
      'condition': condition,
      'acquisitionDate': acquisitionDate,
      'purchasePrice': purchasePrice,
      'source': source,
    };
  }
}
