class TenantAuditLog {
  final String id;
  final String organizationId;
  final String organizationName;
  final String actorId;
  final String actorName;
  final String action;
  final String details;
  final DateTime timestamp;

  TenantAuditLog({
    required this.id,
    required this.organizationId,
    required this.organizationName,
    required this.actorId,
    required this.actorName,
    required this.action,
    required this.details,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'organizationName': organizationName,
        'actorId': actorId,
        'actorName': actorName,
        'action': action,
        'details': details,
        'timestamp': timestamp.toIso8601String(),
      };

  factory TenantAuditLog.fromJson(Map<String, dynamic> json) => TenantAuditLog(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String,
        organizationName: json['organizationName'] as String,
        actorId: json['actorId'] as String,
        actorName: json['actorName'] as String,
        action: json['action'] as String,
        details: json['details'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
