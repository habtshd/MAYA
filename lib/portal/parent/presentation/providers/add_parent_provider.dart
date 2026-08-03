import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/parents/data/models/parent_model.dart';
import 'package:maya_flutter/portal/admin/people/parents/presentation/providers/parent_provider.dart';

class AddParentState {
  final int currentStep;
  final ParentModel draft;
  final bool isSaving;
  final bool isComplete;
  final Map<String, String> validationErrors;
  final String? serverError;

  AddParentState({
    required this.currentStep,
    required this.draft,
    this.isSaving = false,
    this.isComplete = false,
    this.validationErrors = const {},
    this.serverError,
  });

  AddParentState copyWith({
    int? currentStep,
    ParentModel? draft,
    bool? isSaving,
    bool? isComplete,
    Map<String, String>? validationErrors,
    String? serverError,
  }) {
    return AddParentState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      isSaving: isSaving ?? this.isSaving,
      isComplete: isComplete ?? this.isComplete,
      validationErrors: validationErrors ?? this.validationErrors,
      serverError: serverError,
    );
  }
}

class AddParentNotifier extends StateNotifier<AddParentState> {
  final Ref ref;

  AddParentNotifier(this.ref)
      : super(AddParentState(
          currentStep: 0,
          draft: ParentModel(
            id: '', // Will be generated
            fullName: '',
            relation: '',
            email: '',
            phone: '',
            communicationPreference: 'Email',
            isEmergencyContact: false,
            connectedStudents: [],
          ),
        ));

  void nextStep() {
    if (_validateCurrentStep()) {
      if (state.currentStep < 1) {
        state = state
            .copyWith(currentStep: state.currentStep + 1, validationErrors: {});
      }
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state
          .copyWith(currentStep: state.currentStep - 1, validationErrors: {});
    }
  }

  void jumpToStep(int step) {
    if (step >= 0 && step <= 1) {
      state = state.copyWith(currentStep: step, validationErrors: {});
    }
  }

  void updateField({
    String? fullName,
    String? relation,
    String? email,
    String? phone,
    String? communicationPreference,
    bool? isEmergencyContact,
    List<ConnectedStudent>? connectedStudents,
  }) {
    final d = state.draft;
    state = state.copyWith(
      draft: ParentModel(
        id: d.id,
        fullName: fullName ?? d.fullName,
        relation: relation ?? d.relation,
        email: email ?? d.email,
        phone: phone ?? d.phone,
        communicationPreference:
            communicationPreference ?? d.communicationPreference,
        isEmergencyContact: isEmergencyContact ?? d.isEmergencyContact,
        connectedStudents: connectedStudents ?? d.connectedStudents,
      ),
      validationErrors: {},
    );
  }

  bool _validateCurrentStep() {
    final errors = <String, String>{};
    final d = state.draft;

    if (state.currentStep == 0) {
      if (d.fullName.trim().isEmpty) {
        errors['fullName'] = 'Full name is required';
      }
      if (d.relation.trim().isEmpty) {
        errors['relation'] = 'Relationship is required';
      }
      if (d.phone.trim().isEmpty && d.email.trim().isEmpty) {
        errors['contact'] = 'Phone or Email is required';
      }
    } else if (state.currentStep == 1) {
      // Allow parent without students initially, but usually needs at least one
    }

    if (errors.isNotEmpty) {
      state = state.copyWith(validationErrors: errors);
      return false;
    }
    return true;
  }

  Future<void> submit() async {
    if (!_validateCurrentStep()) return;

    state = state.copyWith(isSaving: true, serverError: null);

    try {
      final newParent =
          await ref.read(parentsProvider.notifier).addParent(state.draft);
      if (newParent != null) {
        state =
            state.copyWith(isSaving: false, isComplete: true, draft: newParent);
      } else {
        throw Exception("Failed to save parent");
      }
    } catch (e) {
      state = state.copyWith(isSaving: false, serverError: e.toString());
    }
  }
}

final addParentProvider =
    StateNotifierProvider.autoDispose<AddParentNotifier, AddParentState>((ref) {
  return AddParentNotifier(ref);
});
