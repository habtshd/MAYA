import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/students/data/models/student_model.dart';
import 'package:maya_flutter/portal/admin/people/students/presentation/providers/student_provider.dart';

class AddStudentState {
  final int currentStep;
  final StudentDetails draft;
  final bool isSaving;
  final bool isComplete;
  final Map<String, String> validationErrors;
  final String? serverError;

  AddStudentState({
    required this.currentStep,
    required this.draft,
    this.isSaving = false,
    this.isComplete = false,
    this.validationErrors = const {},
    this.serverError,
  });

  AddStudentState copyWith({
    int? currentStep,
    StudentDetails? draft,
    bool? isSaving,
    bool? isComplete,
    Map<String, String>? validationErrors,
    String? serverError,
  }) {
    return AddStudentState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      isSaving: isSaving ?? this.isSaving,
      isComplete: isComplete ?? this.isComplete,
      validationErrors: validationErrors ?? this.validationErrors,
      serverError: serverError, // allow nulling
    );
  }
}

class AddStudentNotifier extends StateNotifier<AddStudentState> {
  final Ref ref;

  AddStudentNotifier(this.ref)
      : super(AddStudentState(
          currentStep: 0,
          draft: StudentDetails(
            student: Student(
              id: '', // Will be generated
              firstName: '',
              lastName: '',
              preferredName: '',
              fullName: '',
              initials: '',
              avatarUrl: '',
              grade: '',
              section: '',
              homeroom: '',
              nationality: '',
              languages: [],
              gender: '',
              dob: '',
              age: 0,
              enrolled: '',
              admissionDate: DateTime.now().toIso8601String().split('T')[0],
              status: 'Draft',
              academicYear: '',
              attendanceRate: 100,
              gpa: 0,
              paymentStatus: '',
              outstanding: 0.0,
              supportPlan: false,
              guardians: [],
              email: '',
              address: '',
              previousSchool: '',
              homeLanguage: '',
            ),
            grades: [],
            payments: [],
            attendanceRecords: [],
            behaviorIncidents: [],
            timeline: [],
            communications: [],
            reports: [],
            sessions: [],
            documents: [],
            supportPlans: [],
            medicalAlerts: [],
            medical: MedicalRecord(
                bloodType: '',
                allergies: [],
                conditions: [],
                notes: '',
                doctorContact: ''),
            support: SupportRecord(
                hasActivePlan: false,
                type: '',
                nextReviewDate: '',
                goals: [],
                interventions: []),
          ),
        ));

  void nextStep() {
    if (_validateCurrentStep()) {
      if (state.currentStep < 4) {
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
    if (step >= 0 && step <= 4) {
      state = state.copyWith(currentStep: step, validationErrors: {});
    }
  }

  void updateStudentField({
    String? firstName,
    String? lastName,
    String? preferredName,
    String? dob,
    String? gender,
    String? nationality,
    String? homeLanguage,
    List<String>? languages,
    String? grade,
    String? section,
    String? academicYear,
    String? status,
    String? previousSchool,
    List<Guardian>? guardians,
  }) {
    final s = state.draft.student;

    // Auto-compute fullName if first or last changes
    final newFirst = firstName ?? s.firstName;
    final newLast = lastName ?? s.lastName;
    final computedFullName = newFirst.isNotEmpty || newLast.isNotEmpty
        ? '$newFirst $newLast'.trim()
        : '';

    state = state.copyWith(
      draft: state.draft.copyWith(
        student: s.copyWith(
          firstName: newFirst,
          lastName: newLast,
          fullName: computedFullName,
          preferredName: preferredName ?? s.preferredName,
          dob: dob ?? s.dob,
          gender: gender ?? s.gender,
          nationality: nationality ?? s.nationality,
          homeLanguage: homeLanguage ?? s.homeLanguage,
          languages: languages ?? s.languages,
          grade: grade ?? s.grade,
          section: section ?? s.section,
          academicYear: academicYear ?? s.academicYear,
          status: status ?? s.status,
          previousSchool: previousSchool ?? s.previousSchool,
          guardians: guardians ?? s.guardians,
        ),
      ),
      validationErrors: {},
    );
  }

  void updateMedicalRecord(MedicalRecord record) {
    state = state.copyWith(draft: state.draft.copyWith(medical: record));
  }

  void updateSupportRecord(SupportRecord record) {
    final s = state.draft.student;
    state = state.copyWith(
      draft: state.draft.copyWith(
        support: record,
        student: s.copyWith(supportPlan: record.hasActivePlan),
      ),
    );
  }

  bool _validateCurrentStep() {
    final errors = <String, String>{};
    final s = state.draft.student;

    if (state.currentStep == 0) {
      if (s.firstName.trim().isEmpty) {
        errors['firstName'] = 'First name is required';
      }
      if (s.lastName.trim().isEmpty) {
        errors['lastName'] = 'Last name is required';
      }
      if (s.dob.trim().isEmpty) errors['dob'] = 'Date of birth is required';
    } else if (state.currentStep == 1) {
      if (s.guardians.isEmpty) {
        errors['guardians'] = 'At least one guardian is required';
      }
    } else if (state.currentStep == 2) {
      if (s.grade.trim().isEmpty) errors['grade'] = 'Grade is required';
      if (s.academicYear.trim().isEmpty) {
        errors['academicYear'] = 'Academic year is required';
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
      // Simulate network request
      await Future.delayed(const Duration(seconds: 2));

      // Assign ID
      final newId =
          'STU${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
      final finalStudent = state.draft.copyWith(
          student: state.draft.student.copyWith(
        id: newId,
        email:
            '${state.draft.student.fullName.split(' ').first.toLowerCase()}@mayaschool.edu',
      ));

      // We would normally call the repository here.
      // For now we just refresh the students list.
      ref.read(studentsProvider.notifier).fetchStudents();

      state = state.copyWith(
          isSaving: false, isComplete: true, draft: finalStudent);
    } catch (e) {
      state = state.copyWith(isSaving: false, serverError: e.toString());
    }
  }

  Future<void> saveDraft() async {
    state = state.copyWith(isSaving: true);
    await Future.delayed(const Duration(milliseconds: 800));
    // Simulate draft saving
    state = state.copyWith(isSaving: false);
  }
}

final addStudentProvider =
    StateNotifierProvider.autoDispose<AddStudentNotifier, AddStudentState>(
        (ref) {
  return AddStudentNotifier(ref);
});
