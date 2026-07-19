class AlumniModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final int graduationYear;
  final String currentUniversity;
  final String careerField;
  final double totalDonations;

  AlumniModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.graduationYear,
    required this.currentUniversity,
    required this.careerField,
    required this.totalDonations,
  });

  factory AlumniModel.fromJson(Map<String, dynamic> json) {
    return AlumniModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      graduationYear: json['graduationYear'] as int,
      currentUniversity: json['currentUniversity'] as String,
      careerField: json['careerField'] as String,
      totalDonations: (json['totalDonations'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'graduationYear': graduationYear,
      'currentUniversity': currentUniversity,
      'careerField': careerField,
      'totalDonations': totalDonations,
    };
  }

  AlumniModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    int? graduationYear,
    String? currentUniversity,
    String? careerField,
    double? totalDonations,
  }) {
    return AlumniModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      graduationYear: graduationYear ?? this.graduationYear,
      currentUniversity: currentUniversity ?? this.currentUniversity,
      careerField: careerField ?? this.careerField,
      totalDonations: totalDonations ?? this.totalDonations,
    );
  }
}
