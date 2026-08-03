import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';

class AcademicsOverviewTab extends ConsumerWidget {
  const AcademicsOverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final curriculaAsync = ref.watch(curriculaProvider);
    final subjectsAsync = ref.watch(subjectsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Academic Structure',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          curriculaAsync.when(
            data: (curricula) {
              if (curricula.isEmpty) {
                return const Text('No curriculum data available.');
              }
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: curricula
                    .map((c) => _buildCurriculumCard(c, theme))
                    .toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading curriculum: $e'),
          ),
          const SizedBox(height: 32),
          Text('Grade Levels Overview',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          subjectsAsync.when(
            data: (subjects) {
              if (subjects.isEmpty) {
                return const Text('No subjects data available.');
              }
              // Derive grouped grades
              final allGrades =
                  subjects.expand((s) => s.gradeLevels).toSet().toList();

              final earlyYears =
                  allGrades.where((g) => g.contains('Early')).toList();
              final primary = allGrades
                  .where((g) => int.tryParse(g) != null && int.parse(g) <= 5)
                  .toList();
              final middle = allGrades
                  .where((g) =>
                      int.tryParse(g) != null &&
                      int.parse(g) >= 6 &&
                      int.parse(g) <= 8)
                  .toList();
              final high = allGrades
                  .where((g) => int.tryParse(g) != null && int.parse(g) >= 9)
                  .toList();

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  if (earlyYears.isNotEmpty)
                    _buildGradeGroupCard('Early Years', earlyYears, theme),
                  if (primary.isNotEmpty)
                    _buildGradeGroupCard('Primary School', primary, theme),
                  if (middle.isNotEmpty)
                    _buildGradeGroupCard('Middle School', middle, theme),
                  if (high.isNotEmpty)
                    _buildGradeGroupCard('High School', high, theme),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading grades: $e'),
          ),
        ],
      ),
    );
  }

  Widget _buildCurriculumCard(curriculum, ThemeData theme) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book, color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(curriculum.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16))),
            ],
          ),
          const SizedBox(height: 12),
          Text(curriculum.description,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat('${curriculum.supportedGrades.length} Grades'),
              _buildMiniStat('${curriculum.subjectCount} Subjects'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildGradeGroupCard(
      String title, List<String> grades, ThemeData theme) {
    grades
        .sort((a, b) => (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0));
    return Container(
      width: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_outlined, color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16))),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: grades
                .map((g) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(6),
                        border:
                            Border.all(color: theme.dividerColor.withAlpha(25)),
                      ),
                      child: Text(g,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w500)),
                    ))
                .toList(),
          )
        ],
      ),
    );
  }

  Widget _buildMiniStat(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: const TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 12,
              fontWeight: FontWeight.bold)),
    );
  }
}
