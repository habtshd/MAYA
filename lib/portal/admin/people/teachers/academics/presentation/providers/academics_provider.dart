import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/data/models/academic_models.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/data/repositories/academics_repository.dart';

// --- Selected Filters ---

final selectedYearIdProvider = StateProvider<String?>((ref) => null);
final selectedTermIdProvider = StateProvider<String?>((ref) => null);

// --- Data Providers ---

final academicYearsProvider = FutureProvider<List<AcademicYear>>((ref) async {
  final repo = ref.read(academicsRepositoryProvider);
  final years = await repo.getAcademicYears();

  // Auto-select active year if none is selected
  final currentSelected = ref.read(selectedYearIdProvider);
  if (currentSelected == null && years.isNotEmpty) {
    final activeYear =
        years.firstWhere((y) => y.isActive, orElse: () => years.first);
    Future.microtask(
        () => ref.read(selectedYearIdProvider.notifier).state = activeYear.id);
  }
  return years;
});

final academicTermsProvider = FutureProvider<List<AcademicTerm>>((ref) async {
  final yearId = ref.watch(selectedYearIdProvider);
  if (yearId == null) return [];

  final repo = ref.read(academicsRepositoryProvider);
  final terms = await repo.getTerms(yearId);

  // Auto-select first term if current selected doesn't belong to this year
  final currentTermId = ref.read(selectedTermIdProvider);
  final termExists = terms.any((t) => t.id == currentTermId);
  if (!termExists && terms.isNotEmpty) {
    Future.microtask(
        () => ref.read(selectedTermIdProvider.notifier).state = terms.first.id);
  } else if (terms.isEmpty) {
    Future.microtask(
        () => ref.read(selectedTermIdProvider.notifier).state = null);
  }

  return terms;
});

final curriculaProvider = FutureProvider<List<CurriculumModel>>((ref) async {
  final yearId = ref.watch(selectedYearIdProvider);
  if (yearId == null) return [];
  return ref.read(academicsRepositoryProvider).getCurricula(yearId);
});

final gradeLevelsProvider = FutureProvider<List<GradeLevelModel>>((ref) async {
  final yearId = ref.watch(selectedYearIdProvider);
  if (yearId == null) return [];
  return ref.read(academicsRepositoryProvider).getGradeLevels(yearId);
});

final subjectsProvider = FutureProvider<List<AcademicSubject>>((ref) async {
  final yearId = ref.watch(selectedYearIdProvider);
  if (yearId == null) return [];
  return ref.read(academicsRepositoryProvider).getSubjects(yearId);
});

final assessmentsProvider =
    FutureProvider<List<AcademicAssessment>>((ref) async {
  final yearId = ref.watch(selectedYearIdProvider);
  final termId = ref.watch(selectedTermIdProvider);
  if (yearId == null || termId == null) return [];
  return ref.read(academicsRepositoryProvider).getAssessments(yearId, termId);
});

final gradingScalesProvider = FutureProvider<List<GradingScale>>((ref) async {
  return ref.read(academicsRepositoryProvider).getGradingScales();
});

final performanceProvider =
    FutureProvider<List<SubjectPerformance>>((ref) async {
  final yearId = ref.watch(selectedYearIdProvider);
  final termId = ref.watch(selectedTermIdProvider);
  if (yearId == null || termId == null) return [];
  return ref.read(academicsRepositoryProvider).getPerformance(yearId, termId);
});

// --- Aggregated Summaries ---

class AcademicSummary {
  final int classesCount;
  final int gradesCount;
  final int subjectsCount;
  final int termsCount;

  AcademicSummary({
    required this.classesCount,
    required this.gradesCount,
    required this.subjectsCount,
    required this.termsCount,
  });
}

final academicSummaryProvider = Provider<AsyncValue<AcademicSummary>>((ref) {
  final subjectsAsync = ref.watch(subjectsProvider);
  final termsAsync = ref.watch(academicTermsProvider);

  if (subjectsAsync is AsyncLoading || termsAsync is AsyncLoading) {
    return const AsyncLoading();
  }

  if (subjectsAsync is AsyncError) {
    return AsyncError(subjectsAsync.error!, subjectsAsync.stackTrace!);
  }
  if (termsAsync is AsyncError) {
    return AsyncError(termsAsync.error!, termsAsync.stackTrace!);
  }

  final subjects = subjectsAsync.value ?? [];
  final terms = termsAsync.value ?? [];

  final classesCount = subjects.fold<int>(0, (sum, s) => sum + s.classCount);
  final gradesCount = subjects.expand((s) => s.gradeLevels).toSet().length;

  return AsyncData(AcademicSummary(
    classesCount: classesCount,
    gradesCount: gradesCount,
    subjectsCount: subjects.length,
    termsCount: terms.length,
  ));
});
