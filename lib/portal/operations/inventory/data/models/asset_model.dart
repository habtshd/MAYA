class AssetModel {
  final String id;
  final String name;
  final String category; // Electronics, Furniture, Sports, Lab Equipment, etc.
  final String location;
  final String assignedTo; // staffId or classId or ''
  final String status; // Active, Under Maintenance, Disposed, Lost
  final String purchaseDate;
  final double purchasePrice;
  final String serialNumber;
  final String condition; // Excellent, Good, Fair, Poor

  AssetModel({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.assignedTo,
    required this.status,
    required this.purchaseDate,
    required this.purchasePrice,
    required this.serialNumber,
    required this.condition,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      location: json['location'] as String? ?? '',
      assignedTo: json['assignedTo'] as String? ?? '',
      status: json['status'] as String? ?? 'Active',
      purchaseDate: json['purchaseDate'] as String? ?? '',
      purchasePrice: (json['purchasePrice'] as num? ?? 0).toDouble(),
      serialNumber: json['serialNumber'] as String? ?? '',
      condition: json['condition'] as String? ?? 'Good',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'location': location,
        'assignedTo': assignedTo,
        'status': status,
        'purchaseDate': purchaseDate,
        'purchasePrice': purchasePrice,
        'serialNumber': serialNumber,
        'condition': condition,
      };
}
