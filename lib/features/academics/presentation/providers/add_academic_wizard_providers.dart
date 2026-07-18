import 'package:flutter_riverpod/flutter_riverpod.dart';

// generic wizard state for simple ones
class WizardState {
  final int step;
  final bool isSubmitting;
  final String? error;

  WizardState({this.step = 0, this.isSubmitting = false, this.error});

  WizardState copyWith({int? step, bool? isSubmitting, String? error}) {
    return WizardState(
      step: step ?? this.step,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}

class WizardNotifier extends StateNotifier<WizardState> {
  WizardNotifier() : super(WizardState());
  void nextStep() => state = state.copyWith(step: state.step + 1);
  void prevStep() => state = state.copyWith(step: state.step > 0 ? state.step - 1 : 0);
  void setStep(int step) => state = state.copyWith(step: step);
  void setSubmitting(bool value) => state = state.copyWith(isSubmitting: value);
  void setError(String? error) => state = state.copyWith(error: error);
  void reset() => state = WizardState();
}

final addYearProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
final addTermProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
final addCurriculumProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
final addGradeProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
final addSubjectProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
final addAssessmentProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
final addGradingScaleProvider = StateNotifierProvider.autoDispose<WizardNotifier, WizardState>((ref) => WizardNotifier());
