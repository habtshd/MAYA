class ConnectedStudent {
  final String studentId;
  final String fullName;
  final String grade;
  final String className;

  ConnectedStudent({
    required this.studentId,
    required this.fullName,
    required this.grade,
    required this.className,
  });
}

class ParentModel {
  final String id; // Derived or explicitly generated
  final String fullName;
  final String relation;
  final String email;
  final String phone;
  final String communicationPreference;
  final bool isEmergencyContact;
  final List<ConnectedStudent> connectedStudents;

  ParentModel({
    required this.id,
    required this.fullName,
    required this.relation,
    required this.email,
    required this.phone,
    required this.communicationPreference,
    required this.isEmergencyContact,
    required this.connectedStudents,
  });

  String get initials {
    if (fullName.isEmpty) return '?';
    final parts = fullName.split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}
