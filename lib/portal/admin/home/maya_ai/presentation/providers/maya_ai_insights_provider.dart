import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_insight_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/repositories/maya_ai_repository.dart';

class MayaAiInsightsState {
  final bool isLoading;
  final List<AiInsight> insights;
  final AiInsightPriority? selectedPriorityFilter;
  final AiInsightCategory? selectedCategoryFilter;
  final String? error;

  const MayaAiInsightsState({
    this.isLoading = false,
    this.insights = const [],
    this.selectedPriorityFilter,
    this.selectedCategoryFilter,
    this.error,
  });

  List<AiInsight> get filteredInsights {
    return insights.where((insight) {
      if (insight.status == AiInsightStatus.dismissed) return false;
      if (selectedPriorityFilter != null && insight.priority != selectedPriorityFilter) {
        return false;
      }
      if (selectedCategoryFilter != null && insight.category != selectedCategoryFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  MayaAiInsightsState copyWith({
    bool? isLoading,
    List<AiInsight>? insights,
    AiInsightPriority? selectedPriorityFilter,
    bool clearPriorityFilter = false,
    AiInsightCategory? selectedCategoryFilter,
    bool clearCategoryFilter = false,
    String? error,
  }) {
    return MayaAiInsightsState(
      isLoading: isLoading ?? this.isLoading,
      insights: insights ?? this.insights,
      selectedPriorityFilter: clearPriorityFilter ? null : (selectedPriorityFilter ?? this.selectedPriorityFilter),
      selectedCategoryFilter: clearCategoryFilter ? null : (selectedCategoryFilter ?? this.selectedCategoryFilter),
      error: error,
    );
  }
}

class MayaAiInsightsNotifier extends StateNotifier<MayaAiInsightsState> {
  final MayaAiRepository _repository;

  MayaAiInsightsNotifier(this._repository) : super(const MayaAiInsightsState()) {
    loadInsights();
  }

  Future<void> loadInsights() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _repository.getInsights();
      state = state.copyWith(isLoading: false, insights: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setPriorityFilter(AiInsightPriority? priority) {
    if (priority == null) {
      state = state.copyWith(clearPriorityFilter: true);
    } else {
      state = state.copyWith(selectedPriorityFilter: priority);
    }
  }

  void setCategoryFilter(AiInsightCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategoryFilter: true);
    } else {
      state = state.copyWith(selectedCategoryFilter: category);
    }
  }

  Future<void> dismissInsight(String id) async {
    try {
      await _repository.dismissInsight(id);
      final updated = state.insights.map((i) {
        if (i.id == id) return i.copyWith(status: AiInsightStatus.dismissed);
        return i;
      }).toList();
      state = state.copyWith(insights: updated);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void markActioned(String id) {
    final updated = state.insights.map((i) {
      if (i.id == id) return i.copyWith(status: AiInsightStatus.actioned);
      return i;
    }).toList();
    state = state.copyWith(insights: updated);
  }
}

final mayaAiInsightsProvider = StateNotifierProvider<MayaAiInsightsNotifier, MayaAiInsightsState>((ref) {
  final repo = ref.watch(mayaAiRepositoryProvider);
  return MayaAiInsightsNotifier(repo);
});
