import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/canteen/data/models/meal_plan_model.dart';
import 'package:maya_flutter/portal/admin/facility/canteen/data/repositories/canteen_repository.dart';

final canteenRepositoryProvider = Provider<CanteenRepository>((ref) {
  return CanteenRepository();
});

final allMealPlansProvider = FutureProvider<List<MealPlanModel>>((ref) async {
  final repo = ref.watch(canteenRepositoryProvider);
  return repo.getMealPlans();
});

final studentMealPlanProvider =
    FutureProvider.family<MealPlanModel?, String>((ref, studentId) async {
  final repo = ref.watch(canteenRepositoryProvider);
  return repo.getMealPlanForStudent(studentId);
});

class CanteenNotifier extends StateNotifier<AsyncValue<void>> {
  final CanteenRepository _repository;
  final Ref _ref;

  CanteenNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> updateMealPlan(MealPlanModel plan) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateMealPlan(plan);
      _ref.invalidate(allMealPlansProvider);
      _ref.invalidate(studentMealPlanProvider(plan.studentId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final canteenActionProvider =
    StateNotifierProvider<CanteenNotifier, AsyncValue<void>>((ref) {
  return CanteenNotifier(ref.watch(canteenRepositoryProvider), ref);
});
