import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/data/models/laboratories_model.dart';

final laboratoriesProvider = FutureProvider<LaboratoriesModel>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));

  return LaboratoriesModel(
    totalLaboratories: 12,
    activeExperiments: 5,
    equipmentAlerts: 3,
    safetyComplianceScore: 0.98, // 98%
    laboratories: [
      Laboratory(
        id: 'lab_1',
        name: 'Advanced Chemistry Lab A',
        type: 'Chemistry',
        status: 'In Use',
        capacity: 30,
        currentOccupancy: 25,
        supervisor: 'Dr. Emily Chen',
      ),
      Laboratory(
        id: 'lab_2',
        name: 'General Physics Lab B',
        type: 'Physics',
        status: 'Available',
        capacity: 40,
        currentOccupancy: 0,
        supervisor: 'Prof. Robert Boyle',
      ),
      Laboratory(
        id: 'lab_3',
        name: 'Computer Science Lab 1',
        type: 'Computer',
        status: 'In Use',
        capacity: 50,
        currentOccupancy: 48,
        supervisor: 'Alan Turing',
      ),
      Laboratory(
        id: 'lab_4',
        name: 'Biology Research Lab',
        type: 'Biology',
        status: 'Maintenance',
        capacity: 20,
        currentOccupancy: 0,
        supervisor: 'Dr. Jane Goodall',
      ),
    ],
    recentLogs: [
      EquipmentLog(
        id: 'log_1',
        equipmentName: 'Digital Oscilloscope',
        laboratoryName: 'General Physics Lab B',
        action: 'Maintenance Required',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        user: 'Prof. Robert Boyle',
      ),
      EquipmentLog(
        id: 'log_2',
        equipmentName: 'Spectrophotometer',
        laboratoryName: 'Advanced Chemistry Lab A',
        action: 'Checked Out',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        user: 'Dr. Emily Chen',
      ),
      EquipmentLog(
        id: 'log_3',
        equipmentName: 'Microscope Array',
        laboratoryName: 'Biology Research Lab',
        action: 'Safety Inspection Pass',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        user: 'Safety Officer',
      ),
      EquipmentLog(
        id: 'log_4',
        equipmentName: 'Server Rack C',
        laboratoryName: 'Computer Science Lab 1',
        action: 'Routine Check',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        user: 'IT Admin',
      ),
    ],
  );
});
