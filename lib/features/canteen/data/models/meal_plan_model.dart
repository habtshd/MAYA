class MealPlanModel {
  final String id;
  final String studentId;
  final String studentName;
  final String planType; // 'Full Board', 'Lunch Only', 'Pay As You Go'
  final double balance;
  final List<String> dietaryRestrictions;

  MealPlanModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.planType,
    required this.balance,
    required this.dietaryRestrictions,
  });

  factory MealPlanModel.fromJson(Map<String, dynamic> json) {
    return MealPlanModel(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      planType: json['planType'] as String,
      balance: (json['balance'] as num).toDouble(),
      dietaryRestrictions: List<String>.from(json['dietaryRestrictions'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'planType': planType,
      'balance': balance,
      'dietaryRestrictions': dietaryRestrictions,
    };
  }

  MealPlanModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? planType,
    double? balance,
    List<String>? dietaryRestrictions,
  }) {
    return MealPlanModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      planType: planType ?? this.planType,
      balance: balance ?? this.balance,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
    );
  }
}
