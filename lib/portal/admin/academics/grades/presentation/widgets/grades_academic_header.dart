import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/providers/grades_provider.dart';

class GradesAcademicHeader extends ConsumerWidget {
  const GradesAcademicHeader({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notifier = ref.read(gradesProvider.notifier);
    final state = ref.watch(gradesProvider);

    final titleContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Academic Gradebook',
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Monitor student academic performance and enter assessment grades',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
      ],
    );

    final controlsContent = Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildDropdown(
            theme, state.yearFilter, ['All Years', '2023-2024', '2024-2025'],
            (val) {
          if (val != null) notifier.setYearFilter(val);
        }),
        _buildDropdown(theme, state.termFilter,
            ['All Terms', 'Term 1', 'Term 2', 'Term 3'], (val) {
          if (val != null) notifier.setTermFilter(val);
        }),
        _buildDropdown(theme, state.classFilter, [
          'All Classes',
          'Grade 10-A',
          'Grade 10-B',
          'Grade 11-A',
          'Grade 12-Science'
        ], (val) {
          if (val != null) notifier.setClassFilter(val);
        }),
        Container(
          width: isMobile ? double.infinity : 200,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: TextField(
            decoration: const InputDecoration(
              icon: Icon(Icons.search, color: Colors.grey, size: 20),
              hintText: 'Search student...',
              border: InputBorder.none,
            ),
            onChanged: notifier.setSearchQuery,
          ),
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleContent,
          const SizedBox(height: 24),
          controlsContent,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: titleContent,
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 2,
          child: controlsContent,
        ),
      ],
    );
  }

  Widget _buildDropdown(ThemeData theme, String value, List<String> items,
      Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          items: items.map((String val) {
            return DropdownMenuItem<String>(value: val, child: Text(val));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
