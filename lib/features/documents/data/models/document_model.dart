class DocumentModel {
  final String id;
  final String name;
  final String category; // 'Student Documents', 'Reports & Assessments', 'Shared', 'Templates', 'Archived'
  final String mimeType; // 'application/pdf', 'image/jpeg', 'application/docx', etc.
  final String studentName;
  final String studentId;
  final String owner;
  final int fileSizeBytes;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final bool isArchived;
  final String? url;
  final String? description;

  const DocumentModel({
    required this.id,
    required this.name,
    required this.category,
    required this.mimeType,
    required this.studentName,
    required this.studentId,
    required this.owner,
    required this.fileSizeBytes,
    required this.createdAt,
    required this.modifiedAt,
    required this.isArchived,
    this.url,
    this.description,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
      studentName: json['studentName'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      owner: json['owner'] as String? ?? 'System',
      fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      modifiedAt: DateTime.parse(json['modifiedAt'] as String),
      isArchived: json['isArchived'] as bool? ?? false,
      url: json['url'] as String?,
      description: json['description'] as String?,
    );
  }

  String get fileSizeLabel {
    if (fileSizeBytes < 1024) return '${fileSizeBytes}B';
    if (fileSizeBytes < 1024 * 1024) return '${(fileSizeBytes / 1024).toStringAsFixed(1)}KB';
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  String get fileExtension {
    final parts = name.split('.');
    return parts.length > 1 ? parts.last.toUpperCase() : 'FILE';
  }

  DocumentModel copyWith({
    String? id,
    String? name,
    String? category,
    String? mimeType,
    String? studentName,
    String? studentId,
    String? owner,
    int? fileSizeBytes,
    DateTime? createdAt,
    DateTime? modifiedAt,
    bool? isArchived,
    String? url,
    String? description,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      mimeType: mimeType ?? this.mimeType,
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
      owner: owner ?? this.owner,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      isArchived: isArchived ?? this.isArchived,
      url: url ?? this.url,
      description: description ?? this.description,
    );
  }
}
