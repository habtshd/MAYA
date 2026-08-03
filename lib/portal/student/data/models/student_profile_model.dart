class StudentProfileModel {
  final String id;
  final String studentId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String grade;
  final String section;
  final String bloodGroup;
  final String dateOfBirth;
  final String address;
  final String avatarUrl;
  final String emergencyContactName;
  final String emergencyContactPhone;

  StudentProfileModel({
    required this.id,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.grade,
    required this.section,
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.address,
    required this.avatarUrl,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
  });
}
