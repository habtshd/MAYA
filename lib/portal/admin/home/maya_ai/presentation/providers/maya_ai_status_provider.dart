import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_history_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/repositories/maya_ai_repository.dart';

class MayaAiStatusState {
  final bool isLoading;
  final AiSystemStatus? status;
  final String? error;

  const MayaAiStatusState({
    this.isLoading = false,
    this.status,
    this.error,
  });

  MayaAiStatusState copyWith({
    bool? isLoading,
    AiSystemStatus? status,
    String? error,
  }) {
    return MayaAiStatusState(
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
      error: error,
    );
  }
}

class MayaAiStatusNotifier extends StateNotifier<MayaAiStatusState> {
  final MayaAiRepository _repository;

  MayaAiStatusNotifier(this._repository) : super(const MayaAiStatusState()) {
    checkStatus();
  }

  Future<void> checkStatus() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final status = await _repository.getSystemStatus();
      state = state.copyWith(isLoading: false, status: status);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        status: const AiSystemStatus(
          engineStatus: AiEngineStatus(type: AiEngineStatusType.offline, label: 'Unreachable'),
          apiStatus: AiEngineStatus(type: AiEngineStatusType.error, label: 'Error'),
          databaseStatus: AiEngineStatus(type: AiEngineStatusType.degraded, label: 'Unknown'),
          version: '1.0.0',
        ),
      );
    }
  }
}

final mayaAiStatusProvider = StateNotifierProvider<MayaAiStatusNotifier, MayaAiStatusState>((ref) {
  final repo = ref.watch(mayaAiRepositoryProvider);
  return MayaAiStatusNotifier(repo);
});
