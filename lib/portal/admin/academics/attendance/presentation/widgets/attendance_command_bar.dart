import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/providers/attendance_provider.dart';

class AttendanceCommandBar extends ConsumerWidget {
  const AttendanceCommandBar({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(attendanceProvider);
    final notifier = ref.read(attendanceProvider.notifier);

    final formattedDate =
        DateFormat('EEEE, MMM d, yyyy').format(state.selectedDate);

    final content = [
      Expanded(
        flex: isMobile ? 0 : 1,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => notifier.setDate(
                  state.selectedDate.subtract(const Duration(days: 1))),
            ),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: state.selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) notifier.setDate(date);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  formattedDate,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => notifier
                  .setDate(state.selectedDate.add(const Duration(days: 1))),
            ),
          ],
        ),
      ),
      if (isMobile) const SizedBox(height: 16),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: state.classFilter,
                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                items: [
                  'All Classes',
                  'Grade 10-A',
                  'Grade 10-B',
                  'Grade 11-A',
                  'Grade 12-Science'
                ].map((String value) {
                  return DropdownMenuItem<String>(
                      value: value, child: Text(value));
                }).toList(),
                onChanged: (val) {
                  if (val != null) notifier.setClassFilter(val);
                },
              ),
            ),
          ),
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
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.how_to_reg),
            label: const Text('Mark All Present'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ],
      ),
    ];

    if (isMobile) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: content);
    }
    return Row(
        crossAxisAlignment: CrossAxisAlignment.center, children: content);
  }
}
