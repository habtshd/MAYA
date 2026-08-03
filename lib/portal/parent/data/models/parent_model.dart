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

  factory ConnectedStudent.fromJson(Map<String, dynamic> json) {
    return ConnectedStudent(
      studentId: json['studentId'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      className: json['className'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'fullName': fullName,
      'grade': grade,
      'className': className,
    };
  }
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

  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      relation: json['relation'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      communicationPreference: json['communicationPreference'] as String? ?? 'Email',
      isEmergencyContact: json['isEmergencyContact'] as bool? ?? false,
      connectedStudents: (json['connectedStudents'] as List<dynamic>?)
              ?.map((e) => ConnectedStudent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'relation': relation,
      'email': email,
      'phone': phone,
      'communicationPreference': communicationPreference,
      'isEmergencyContact': isEmergencyContact,
      'connectedStudents': connectedStudents.map((e) => e.toJson()).toList(),
    };
  }

  String get initials {
    if (fullName.isEmpty) return '?';
    final parts = fullName.split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}
