import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/providers/calendar_provider.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/dialogs/create_event_sheet.dart';

class CalendarToolbar extends ConsumerWidget {
  const CalendarToolbar({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final notifier = ref.read(calendarProvider.notifier);
    final theme = Theme.of(context);

    // Simple date formatter for the header
    final monthNames = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final dateStr = '${monthNames[state.selectedDate.month - 1]} ${state.selectedDate.year}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor.withAlpha(25))),
      ),
      child: isMobile ? _buildMobileToolbar(context, state, notifier, theme, dateStr) : _buildDesktopToolbar(context, state, notifier, theme, dateStr),
    );
  }

  Widget _buildDesktopToolbar(BuildContext context, CalendarState state, CalendarNotifier notifier, ThemeData theme, String dateStr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left side: Navigation
        Row(
          children: [
            Text(dateStr, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(width: 24),
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => _navigatePrev(state, notifier),
            ),
            OutlinedButton(
              onPressed: () => notifier.setSelectedDate(DateTime.now()),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                side: BorderSide(color: theme.dividerColor.withAlpha(50)),
              ),
              child: const Text('Today'),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => _navigateNext(state, notifier),
            ),
          ],
        ),
        
        // Right side: Views and Actions
        Row(
          children: [
            // View Selector
            Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.dividerColor.withAlpha(50)),
              ),
              child: Row(
                children: CalendarViewType.values.map((view) {
                  final isSelected = state.activeView == view;
                  return InkWell(
                    onTap: () => notifier.setView(view),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? theme.primaryColor.withAlpha(20) : Colors.transparent,
                        borderRadius: BorderRadius.circular(7), // slightly less than container to fit inside
                      ),
                      child: Text(
                        view.name[0].toUpperCase() + view.name.substring(1),
                        style: TextStyle(
                          color: isSelected ? theme.primaryColor : Colors.grey,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const CreateEventSheet(),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Event'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileToolbar(BuildContext context, CalendarState state, CalendarNotifier notifier, ThemeData theme, String dateStr) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dateStr, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _navigatePrev(state, notifier)),
                IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _navigateNext(state, notifier)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: CalendarViewType.values.map((view) {
              final isSelected = state.activeView == view;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(view.name[0].toUpperCase() + view.name.substring(1)),
                  selected: isSelected,
                  onSelected: (_) => notifier.setView(view),
                  selectedColor: theme.primaryColor.withAlpha(20),
                  labelStyle: TextStyle(
                    color: isSelected ? theme.primaryColor : Colors.grey,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _navigatePrev(CalendarState state, CalendarNotifier notifier) {
    if (state.activeView == CalendarViewType.month) {
      notifier.setSelectedDate(DateTime(state.selectedDate.year, state.selectedDate.month - 1, state.selectedDate.day));
    } else if (state.activeView == CalendarViewType.week) {
      notifier.setSelectedDate(state.selectedDate.subtract(const Duration(days: 7)));
    } else {
      notifier.setSelectedDate(state.selectedDate.subtract(const Duration(days: 1)));
    }
  }

  void _navigateNext(CalendarState state, CalendarNotifier notifier) {
    if (state.activeView == CalendarViewType.month) {
      notifier.setSelectedDate(DateTime(state.selectedDate.year, state.selectedDate.month + 1, state.selectedDate.day));
    } else if (state.activeView == CalendarViewType.week) {
      notifier.setSelectedDate(state.selectedDate.add(const Duration(days: 7)));
    } else {
      notifier.setSelectedDate(state.selectedDate.add(const Duration(days: 1)));
    }
  }
}
