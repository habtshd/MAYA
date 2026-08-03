class MaintenanceModel {
  final String id;
  final String assetId;
  final String assetName;
  final String type; // Routine, Repair, Inspection
  final String status; // Scheduled, In Progress, Completed, Cancelled
  final String scheduledDate;
  final String? completedDate;
  final String notes;
  final double cost;

  MaintenanceModel({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.type,
    required this.status,
    required this.scheduledDate,
    this.completedDate,
    required this.notes,
    required this.cost,
  });

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceModel(
      id: json['id'] as String? ?? '',
      assetId: json['assetId'] as String? ?? '',
      assetName: json['assetName'] as String? ?? '',
      type: json['type'] as String? ?? 'Routine',
      status: json['status'] as String? ?? 'Scheduled',
      scheduledDate: json['scheduledDate'] as String? ?? '',
      completedDate: json['completedDate'] as String?,
      notes: json['notes'] as String? ?? '',
      cost: (json['cost'] as num? ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'assetId': assetId,
        'assetName': assetName,
        'type': type,
        'status': status,
        'scheduledDate': scheduledDate,
        'completedDate': completedDate,
        'notes': notes,
        'cost': cost,
      };
}
