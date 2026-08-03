import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';

class AcademicsCurriculumTab extends ConsumerWidget {
  const AcademicsCurriculumTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final curriculaAsync = ref.watch(curriculaProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: curriculaAsync.when(
        data: (curricula) {
          if (curricula.isEmpty) {
            return const Center(child: Text('No curriculum data available.'));
          }
          return Wrap(
            spacing: 24,
            runSpacing: 24,
            children: curricula
                .map((c) => _buildDetailedCurriculumCard(c, theme))
                .toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading curriculum: $e')),
      ),
    );
  }

  Widget _buildDetailedCurriculumCard(curriculum, ThemeData theme) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(curriculum.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 20)),
              IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Text(curriculum.description,
              style: const TextStyle(color: Colors.grey, height: 1.5)),
          const SizedBox(height: 24),
          _buildRowDetail('Grades Supported',
              '${curriculum.supportedGrades.first} – ${curriculum.supportedGrades.last}'),
          const SizedBox(height: 12),
          _buildRowDetail('Total Subjects', '${curriculum.subjectCount}'),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.subject, size: 16),
                  label: const Text('Assign Subjects'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.school, size: 16),
                  label: const Text('Assign Grades'),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildRowDetail(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
