import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_history_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/repositories/maya_ai_repository.dart';

class MayaAiHistoryState {
  final bool isLoading;
  final List<AiHistoryEntry> entries;
  final AiHistoryType? selectedTypeFilter;
  final String? error;

  const MayaAiHistoryState({
    this.isLoading = false,
    this.entries = const [],
    this.selectedTypeFilter,
    this.error,
  });

  List<AiHistoryEntry> get filteredEntries {
    if (selectedTypeFilter == null) return entries;
    return entries.where((e) => e.type == selectedTypeFilter).toList();
  }

  MayaAiHistoryState copyWith({
    bool? isLoading,
    List<AiHistoryEntry>? entries,
    AiHistoryType? selectedTypeFilter,
    bool clearTypeFilter = false,
    String? error,
  }) {
    return MayaAiHistoryState(
      isLoading: isLoading ?? this.isLoading,
      entries: entries ?? this.entries,
      selectedTypeFilter: clearTypeFilter ? null : (selectedTypeFilter ?? this.selectedTypeFilter),
      error: error,
    );
  }
}

class MayaAiHistoryNotifier extends StateNotifier<MayaAiHistoryState> {
  final MayaAiRepository _repository;

  MayaAiHistoryNotifier(this._repository) : super(const MayaAiHistoryState()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _repository.getHistory();
      state = state.copyWith(isLoading: false, entries: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setTypeFilter(AiHistoryType? type) {
    if (type == null) {
      state = state.copyWith(clearTypeFilter: true);
    } else {
      state = state.copyWith(selectedTypeFilter: type);
    }
  }
}

final mayaAiHistoryProvider = StateNotifierProvider<MayaAiHistoryNotifier, MayaAiHistoryState>((ref) {
  final repo = ref.watch(mayaAiRepositoryProvider);
  return MayaAiHistoryNotifier(repo);
});
