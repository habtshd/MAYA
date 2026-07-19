class DepartmentModel {
  final String id;
  final String name;
  final String headOfDepartmentId;
  final String headOfDepartmentName;
  final String description;
  final int employeeCount;

  DepartmentModel({
    required this.id,
    required this.name,
    required this.headOfDepartmentId,
    required this.headOfDepartmentName,
    required this.description,
    required this.employeeCount,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      headOfDepartmentId: json['headOfDepartmentId'] as String? ?? '',
      headOfDepartmentName: json['headOfDepartmentName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      employeeCount: json['employeeCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'headOfDepartmentId': headOfDepartmentId,
      'headOfDepartmentName': headOfDepartmentName,
      'description': description,
      'employeeCount': employeeCount,
    };
  }
}
