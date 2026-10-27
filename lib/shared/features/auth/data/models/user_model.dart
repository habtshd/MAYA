class UserModel {
  final String id;
  final String email;
  final String role;
  final String name;
  final String organizationId;
  final List<String> permissions;
  final String status;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.name,
    this.organizationId = 'org-maya-default',
    this.permissions = const [],
    this.status = 'active',
  });

  bool get isSuperAdmin => role == 'super_admin';
  bool get isSchoolAdmin => role == 'super_admin' || role == 'admin' || role == 'principal';

  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;
    return permissions.contains(permission);
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? role,
    String? name,
    String? organizationId,
    List<String>? permissions,
    String? status,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      name: name ?? this.name,
      organizationId: organizationId ?? this.organizationId,
      permissions: permissions ?? this.permissions,
      status: status ?? this.status,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'admin',
      name: json['name'] as String? ?? '',
      organizationId: json['organizationId'] as String? ?? 'org-maya-default',
      permissions: (json['permissions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'name': name,
      'organizationId': organizationId,
      'permissions': permissions,
      'status': status,
    };
  }
}
