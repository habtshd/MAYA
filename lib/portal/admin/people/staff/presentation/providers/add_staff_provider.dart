import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/staff_model.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/providers/staff_provider.dart';

class AddStaffState {
  final int currentStep;
  final StaffModel draft;
  final bool isSaving;
  final bool isComplete;
  final Map<String, String> validationErrors;
  final String? serverError;

  AddStaffState({
    required this.currentStep,
    required this.draft,
    this.isSaving = false,
    this.isComplete = false,
    this.validationErrors = const {},
    this.serverError,
  });

  AddStaffState copyWith({
    int? currentStep,
    StaffModel? draft,
    bool? isSaving,
    bool? isComplete,
    Map<String, String>? validationErrors,
    String? serverError,
  }) {
    return AddStaffState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      isSaving: isSaving ?? this.isSaving,
      isComplete: isComplete ?? this.isComplete,
      validationErrors: validationErrors ?? this.validationErrors,
      serverError: serverError,
    );
  }
}

class AddStaffNotifier extends StateNotifier<AddStaffState> {
  final Ref ref;

  AddStaffNotifier(this.ref)
      : super(AddStaffState(
          currentStep: 0,
          draft: StaffModel(
            id: '', // Will be generated
            firstName: '',
            lastName: '',
            fullName: '',
            email: '',
            phone: '',
            jobTitle: '',
            department: '',
            employmentStatus: 'Full-time',
            dateJoined: DateTime.now().toIso8601String().split('T')[0],
            status: 'active',
            workLocation: 'Main Campus',
            avatarUrl: '',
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
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? jobTitle,
    String? department,
    String? employmentStatus,
    String? dateJoined,
    String? workLocation,
  }) {
    final d = state.draft;
    final newFirst = firstName ?? d.firstName;
    final newLast = lastName ?? d.lastName;
    final computedFullName = newFirst.isNotEmpty || newLast.isNotEmpty
        ? '$newFirst $newLast'.trim()
        : '';

    state = state.copyWith(
      draft: StaffModel(
        id: d.id,
        firstName: newFirst,
        lastName: newLast,
        fullName: computedFullName,
        email: email ?? d.email,
        phone: phone ?? d.phone,
        jobTitle: jobTitle ?? d.jobTitle,
        department: department ?? d.department,
        employmentStatus: employmentStatus ?? d.employmentStatus,
        dateJoined: dateJoined ?? d.dateJoined,
        status: d.status,
        workLocation: workLocation ?? d.workLocation,
        avatarUrl: d.avatarUrl,
      ),
      validationErrors: {},
    );
  }

  bool _validateCurrentStep() {
    final errors = <String, String>{};
    final d = state.draft;

    if (state.currentStep == 0) {
      if (d.firstName.trim().isEmpty) {
        errors['firstName'] = 'First name is required';
      }
      if (d.lastName.trim().isEmpty) {
        errors['lastName'] = 'Last name is required';
      }
      if (d.email.trim().isEmpty) errors['email'] = 'Email is required';
    } else if (state.currentStep == 1) {
      if (d.jobTitle.trim().isEmpty) {
        errors['jobTitle'] = 'Job title is required';
      }
      if (d.department.trim().isEmpty) {
        errors['department'] = 'Department is required';
      }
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
      final newStaff =
          await ref.read(staffProvider.notifier).addStaff(state.draft);
      if (newStaff != null) {
        state =
            state.copyWith(isSaving: false, isComplete: true, draft: newStaff);
      } else {
        throw Exception("Failed to save staff");
      }
    } catch (e) {
      state = state.copyWith(isSaving: false, serverError: e.toString());
    }
  }
}

final addStaffProvider =
    StateNotifierProvider.autoDispose<AddStaffNotifier, AddStaffState>((ref) {
  return AddStaffNotifier(ref);
});
