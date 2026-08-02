import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/portal/pages/operations/canteen/data/models/meal_plan_model.dart';
import 'package:maya_flutter/core/network/mock_canteen_data.dart';

class CanteenRepository {
  static const String _mealPlansKey = 'canteen_meal_plans_data';

  Future<List<MealPlanModel>> getMealPlans() async {
    final data = await _getRawData();
    return data.map((e) => MealPlanModel.fromJson(e)).toList();
  }

  Future<MealPlanModel?> getMealPlanForStudent(String studentId) async {
    final data = await _getRawData();
    try {
      final planData = data.firstWhere((p) => p['studentId'] == studentId);
      return MealPlanModel.fromJson(planData);
    } catch (e) {
      return null;
    }
  }

  Future<void> addMealPlan(MealPlanModel plan) async {
    final data = await _getRawData();
    data.add(plan.toJson());
    await _saveRawData(data);
  }

  Future<void> updateMealPlan(MealPlanModel plan) async {
    final data = await _getRawData();
    final index = data.indexWhere((e) => e['id'] == plan.id);
    if (index != -1) {
      data[index] = plan.toJson();
      await _saveRawData(data);
    }
  }

  // --- Local Persistence Helpers ---
  Future<List<Map<String, dynamic>>> _getRawData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_mealPlansKey);
    if (jsonStr == null) {
      final initialData = MockCanteenData.mockMealPlans;
      await _saveRawData(initialData);
      return List<Map<String, dynamic>>.from(initialData);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(jsonStr));
  }

  Future<void> _saveRawData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mealPlansKey, jsonEncode(data));
  }
}
