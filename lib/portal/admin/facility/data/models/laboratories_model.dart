class LaboratoriesModel {
  final int totalLaboratories;
  final int activeExperiments;
  final int equipmentAlerts;
  final double safetyComplianceScore; // e.g. 0.98 for 98%
  final List<Laboratory> laboratories;
  final List<EquipmentLog> recentLogs;

  LaboratoriesModel({
    required this.totalLaboratories,
    required this.activeExperiments,
    required this.equipmentAlerts,
    required this.safetyComplianceScore,
    required this.laboratories,
    required this.recentLogs,
  });
}

class Laboratory {
  final String id;
  final String name;
  final String type; // e.g. "Chemistry", "Physics", "Computer"
  final String status; // "In Use", "Available", "Maintenance"
  final int capacity;
  final int currentOccupancy;
  final String supervisor;

  Laboratory({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.capacity,
    required this.currentOccupancy,
    required this.supervisor,
  });
}

class EquipmentLog {
  final String id;
  final String equipmentName;
  final String laboratoryName;
  final String action; // "Checked Out", "Maintenance", "Inspection"
  final DateTime timestamp;
  final String user;

  EquipmentLog({
    required this.id,
    required this.equipmentName,
    required this.laboratoryName,
    required this.action,
    required this.timestamp,
    required this.user,
  });
}
