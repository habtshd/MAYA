import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubjectAssignment {
  final String subjectName;
  final String? teacherId;

  SubjectAssignment({required this.subjectName, this.teacherId});

  SubjectAssignment copyWith({
    String? subjectName,
    String? teacherId,
  }) {
    return SubjectAssignment(
      subjectName: subjectName ?? this.subjectName,
      teacherId: teacherId ?? this.teacherId,
    );
  }
}

class AddClassState {
  final int currentStep;
  
  // Step 1
  final String className;
  final String classCode;
  final String academicYear;
  
  // Step 2
  final String curriculum;
  final String section;
  final String gradeLevel;

  // Step 3
  final String primaryTeacherId;
  final List<String> additionalTeacherIds;
  final List<SubjectAssignment> subjects;
  final int capacity;
  final String room;
  
  // Status
  final bool isSubmitting;
  final String? error;

  AddClassState({
    this.currentStep = 0,
    this.className = '',
    this.classCode = '',
    this.academicYear = '',
    this.curriculum = '',
    this.section = '',
    this.gradeLevel = '',
    this.primaryTeacherId = '',
    this.additionalTeacherIds = const [],
    this.subjects = const [],
    this.capacity = 30,
    this.room = '',
    this.isSubmitting = false,
    this.error,
  });

  AddClassState copyWith({
    int? currentStep,
    String? className,
    String? classCode,
    String? academicYear,
    String? curriculum,
    String? section,
    String? gradeLevel,
    String? primaryTeacherId,
    List<String>? additionalTeacherIds,
    List<SubjectAssignment>? subjects,
    int? capacity,
    String? room,
    bool? isSubmitting,
    String? error,
  }) {
    return AddClassState(
      currentStep: currentStep ?? this.currentStep,
      className: className ?? this.className,
      classCode: classCode ?? this.classCode,
      academicYear: academicYear ?? this.academicYear,
      curriculum: curriculum ?? this.curriculum,
      section: section ?? this.section,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      primaryTeacherId: primaryTeacherId ?? this.primaryTeacherId,
      additionalTeacherIds: additionalTeacherIds ?? this.additionalTeacherIds,
      subjects: subjects ?? this.subjects,
      capacity: capacity ?? this.capacity,
      room: room ?? this.room,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
  
  // Generate class code automatically if not manually set
  String get generatedClassCode {
    if (className.isEmpty) return '';
    final parts = className.split(' ');
    if (parts.isEmpty) return '';
    
    String code = parts.first.substring(0, 1).toUpperCase();
    if (parts.length > 1) {
      code += parts[1].toUpperCase();
    } else {
      code += parts.first.substring(parts.first.length - 1).toUpperCase();
    }
    
    String yearPart = '';
    if (academicYear.isNotEmpty) {
       final years = academicYear.split('/');
       if (years.isNotEmpty) {
         yearPart = '-${years.first.trim()}';
       }
    }
    
    return 'C-$code$yearPart';
  }
}

class AddClassNotifier extends StateNotifier<AddClassState> {
  AddClassNotifier() : super(AddClassState());

  void setStep(int step) {
    if (step >= 0 && step <= 3) {
      state = state.copyWith(currentStep: step);
    }
  }

  void nextStep() {
    if (state.currentStep < 3) {
      // Basic validation before moving next
      if (state.currentStep == 0 && state.className.trim().isEmpty) return;
      if (state.currentStep == 1 && (state.gradeLevel.isEmpty || state.section.isEmpty)) return;
      
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void prevStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void updateClassName(String name) {
    state = state.copyWith(className: name);
  }

  void updateClassCode(String code) {
    state = state.copyWith(classCode: code);
  }

  void updateAcademicYear(String year) {
    state = state.copyWith(academicYear: year);
  }

  void updateCurriculum(String curriculum) {
    state = state.copyWith(curriculum: curriculum);
  }

  void updateSection(String section) {
    state = state.copyWith(section: section, gradeLevel: ''); // Reset grade level when section changes
  }

  void updateGradeLevel(String grade) {
    state = state.copyWith(gradeLevel: grade);
  }

  void setPrimaryTeacher(String teacherId) {
    state = state.copyWith(primaryTeacherId: teacherId);
  }

  void addAdditionalTeacher(String teacherId) {
    if (!state.additionalTeacherIds.contains(teacherId) && state.primaryTeacherId != teacherId) {
      state = state.copyWith(additionalTeacherIds: [...state.additionalTeacherIds, teacherId]);
    }
  }

  void removeAdditionalTeacher(String teacherId) {
    state = state.copyWith(
      additionalTeacherIds: state.additionalTeacherIds.where((id) => id != teacherId).toList(),
    );
  }

  void addSubject(String subjectName) {
    if (!state.subjects.any((s) => s.subjectName == subjectName)) {
      state = state.copyWith(subjects: [
        ...state.subjects,
        SubjectAssignment(subjectName: subjectName)
      ]);
    }
  }

  void removeSubject(String subjectName) {
    state = state.copyWith(
      subjects: state.subjects.where((s) => s.subjectName != subjectName).toList(),
    );
  }
  
  void setSubjectTeacher(String subjectName, String? teacherId) {
    final updatedSubjects = state.subjects.map((s) {
      if (s.subjectName == subjectName) {
        return s.copyWith(teacherId: teacherId);
      }
      return s;
    }).toList();
    state = state.copyWith(subjects: updatedSubjects);
  }

  void updateCapacity(int capacity) {
    state = state.copyWith(capacity: capacity);
  }

  void updateRoom(String room) {
    state = state.copyWith(room: room);
  }
  
  void setSubmitting(bool submitting) {
    state = state.copyWith(isSubmitting: submitting);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void reset() {
    state = AddClassState();
  }
}

final addClassProvider = StateNotifierProvider.autoDispose<AddClassNotifier, AddClassState>((ref) {
  return AddClassNotifier();
});
