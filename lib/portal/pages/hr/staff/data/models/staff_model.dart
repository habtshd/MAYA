class StaffModel {
  final String id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String phone;
  final String jobTitle;
  final String department;
  final String employmentStatus;
  final String dateJoined;
  final String status;
  final String workLocation;
  final String avatarUrl;

  StaffModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.department,
    required this.employmentStatus,
    required this.dateJoined,
    required this.status,
    required this.workLocation,
    required this.avatarUrl,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? '',
      department: json['department'] as String? ?? '',
      employmentStatus: json['employmentStatus'] as String? ?? '',
      dateJoined: json['dateJoined'] as String? ?? '',
      status: json['status'] as String? ?? '',
      workLocation: json['workLocation'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'jobTitle': jobTitle,
      'department': department,
      'employmentStatus': employmentStatus,
      'dateJoined': dateJoined,
      'status': status,
      'workLocation': workLocation,
      'avatarUrl': avatarUrl,
    };
  }

  String get initials {
    if (firstName.isEmpty && lastName.isEmpty) return '?';
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.toUpperCase();
  }
}
