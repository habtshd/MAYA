import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/parent_model.dart';
import '../../../students/presentation/providers/student_provider.dart';

final parentsProvider = Provider<List<ParentModel>>((ref) {
  final studentsState = ref.watch(studentsProvider);

  final Map<String, ParentModel> parentsMap = {};

  for (final student in studentsState.students) {
    for (final guardian in student.guardians) {
      // Create a unique key for grouping. Email is best, fallback to name.
      final key = guardian.email.isNotEmpty ? guardian.email : guardian.name;

      final connectedStudent = ConnectedStudent(
        studentId: student.id,
        fullName: student.fullName,
        grade: student.grade,
        className: student.section,
      );

      if (parentsMap.containsKey(key)) {
        // Add student to existing parent
        parentsMap[key]!.connectedStudents.add(connectedStudent);
        // If one student marks them as emergency contact, ensure they are marked globally
        if (guardian.isEmergencyContact) {
          final existing = parentsMap[key]!;
          parentsMap[key] = ParentModel(
            id: existing.id,
            fullName: existing.fullName,
            relation: existing.relation,
            email: existing.email,
            phone: existing.phone,
            communicationPreference: existing.communicationPreference,
            isEmergencyContact: true,
            connectedStudents: existing.connectedStudents,
          );
        }
      } else {
        // Create new parent
        parentsMap[key] = ParentModel(
          id: 'P-${key.hashCode.abs()}', // Generate a pseudo-ID
          fullName: guardian.name,
          relation: guardian.relation,
          email: guardian.email,
          phone: guardian.phone,
          communicationPreference: guardian.email.isNotEmpty
              ? 'Message'
              : 'Phone', // Default preference
          isEmergencyContact: guardian.isEmergencyContact,
          connectedStudents: [connectedStudent],
        );
      }
    }
  }

  return parentsMap.values.toList();
});

class ParentFilterState {
  final String searchQuery;
  final String? relationFilter;
  final String? gradeFilter;
  final String? classFilter;
  final String? commPreferenceFilter;
  final bool? isEmergencyContactFilter;
  final bool? multipleChildrenFilter;
  final String sortBy;
  final bool sortAscending;

  ParentFilterState({
    this.searchQuery = '',
    this.relationFilter,
    this.gradeFilter,
    this.classFilter,
    this.commPreferenceFilter,
    this.isEmergencyContactFilter,
    this.multipleChildrenFilter,
    this.sortBy = 'name',
    this.sortAscending = true,
  });

  ParentFilterState copyWith({
    String? searchQuery,
    String? relationFilter,
    String? gradeFilter,
    String? classFilter,
    String? commPreferenceFilter,
    bool? isEmergencyContactFilter,
    bool? multipleChildrenFilter,
    String? sortBy,
    bool? sortAscending,
  }) {
    return ParentFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      relationFilter: relationFilter ?? this.relationFilter,
      gradeFilter: gradeFilter ?? this.gradeFilter,
      classFilter: classFilter ?? this.classFilter,
      commPreferenceFilter: commPreferenceFilter ?? this.commPreferenceFilter,
      isEmergencyContactFilter:
          isEmergencyContactFilter ?? this.isEmergencyContactFilter,
      multipleChildrenFilter:
          multipleChildrenFilter ?? this.multipleChildrenFilter,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  ParentFilterState clearFilters() {
    return ParentFilterState(
      searchQuery: searchQuery, // Preserve search query
      sortBy: sortBy,
      sortAscending: sortAscending,
    );
  }
}

class ParentFilterNotifier extends StateNotifier<ParentFilterState> {
  ParentFilterNotifier() : super(ParentFilterState());

  void updateSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void updateRelationFilter(String? relation) {
    state = state.copyWith(relationFilter: relation);
  }

  void updateGradeFilter(String? grade) {
    state = state.copyWith(gradeFilter: grade);
  }

  void updateClassFilter(String? className) {
    state = state.copyWith(classFilter: className);
  }

  void toggleSort(String field) {
    if (state.sortBy == field) {
      state = state.copyWith(sortAscending: !state.sortAscending);
    } else {
      state = state.copyWith(sortBy: field, sortAscending: true);
    }
  }

  void clearFilter(String filterType) {
    switch (filterType) {
      case 'relation':
        state = ParentFilterState(
          searchQuery: state.searchQuery,
          gradeFilter: state.gradeFilter,
          classFilter: state.classFilter,
          commPreferenceFilter: state.commPreferenceFilter,
          isEmergencyContactFilter: state.isEmergencyContactFilter,
          multipleChildrenFilter: state.multipleChildrenFilter,
          sortBy: state.sortBy,
          sortAscending: state.sortAscending,
        );
        break;
      case 'grade':
        state = ParentFilterState(
          searchQuery: state.searchQuery,
          relationFilter: state.relationFilter,
          classFilter: state.classFilter,
          commPreferenceFilter: state.commPreferenceFilter,
          isEmergencyContactFilter: state.isEmergencyContactFilter,
          multipleChildrenFilter: state.multipleChildrenFilter,
          sortBy: state.sortBy,
          sortAscending: state.sortAscending,
        );
        break;
      case 'class':
        state = ParentFilterState(
          searchQuery: state.searchQuery,
          relationFilter: state.relationFilter,
          gradeFilter: state.gradeFilter,
          commPreferenceFilter: state.commPreferenceFilter,
          isEmergencyContactFilter: state.isEmergencyContactFilter,
          multipleChildrenFilter: state.multipleChildrenFilter,
          sortBy: state.sortBy,
          sortAscending: state.sortAscending,
        );
        break;
    }
  }

  void clearAllFilters() {
    state = state.clearFilters();
  }
}

final parentFilterProvider =
    StateNotifierProvider<ParentFilterNotifier, ParentFilterState>((ref) {
  return ParentFilterNotifier();
});

final filteredParentsProvider = Provider<List<ParentModel>>((ref) {
  final parents = ref.watch(parentsProvider);
  final filterState = ref.watch(parentFilterProvider);

  var filtered = parents.where((parent) {
    // Search
    if (filterState.searchQuery.isNotEmpty) {
      final query = filterState.searchQuery.toLowerCase();
      final matchesName = parent.fullName.toLowerCase().contains(query);
      final matchesPhone = parent.phone.toLowerCase().contains(query);
      final matchesEmail = parent.email.toLowerCase().contains(query);
      final matchesStudent = parent.connectedStudents
          .any((s) => s.fullName.toLowerCase().contains(query));

      if (!matchesName && !matchesPhone && !matchesEmail && !matchesStudent)
        return false;
    }

    // Relation Filter
    if (filterState.relationFilter != null &&
        filterState.relationFilter!.isNotEmpty) {
      if (parent.relation != filterState.relationFilter) return false;
    }

    // Grade Filter
    if (filterState.gradeFilter != null &&
        filterState.gradeFilter!.isNotEmpty) {
      if (!parent.connectedStudents
          .any((s) => s.grade == filterState.gradeFilter)) return false;
    }

    // Class Filter
    if (filterState.classFilter != null &&
        filterState.classFilter!.isNotEmpty) {
      if (!parent.connectedStudents
          .any((s) => s.className == filterState.classFilter)) return false;
    }

    // Multiple Children
    if (filterState.multipleChildrenFilter == true) {
      if (parent.connectedStudents.length <= 1) return false;
    }

    // Emergency Contact
    if (filterState.isEmergencyContactFilter == true) {
      if (!parent.isEmergencyContact) return false;
    }

    return true;
  }).toList();

  // Sort
  filtered.sort((a, b) {
    int comparison;
    switch (filterState.sortBy) {
      case 'name':
        comparison = a.fullName.compareTo(b.fullName);
        break;
      case 'students':
        comparison =
            a.connectedStudents.length.compareTo(b.connectedStudents.length);
        break;
      default:
        comparison = 0;
    }
    return filterState.sortAscending ? comparison : -comparison;
  });

  return filtered;
});
