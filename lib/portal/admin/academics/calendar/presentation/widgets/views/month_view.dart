import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/providers/calendar_provider.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/data/models/calendar_event_model.dart';

class MonthView extends ConsumerWidget {
  const MonthView({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final theme = Theme.of(context);
    final events = ref.read(calendarProvider.notifier).filteredEvents;

    final selectedDate = state.selectedDate;
    final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final lastDayOfMonth =
        DateTime(selectedDate.year, selectedDate.month + 1, 0);

    // Calculate days to pad before the 1st
    int daysBefore = firstDayOfMonth.weekday % 7;
    if (daysBefore == 0) {
      daysBefore = 7; // Assuming Sunday is first day (0 offset)
    }

    final int totalCells = daysBefore + lastDayOfMonth.day;
    final int totalRows = (totalCells / 7).ceil();
    final int totalGridCells = totalRows * 7;

    return Column(
      children: [
        // Days of week header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: theme.dividerColor.withAlpha(25)))),
          child: Row(
            children:
                ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) {
              return Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey),
                ),
              );
            }).toList(),
          ),
        ),

        // Calendar Grid
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellHeight = constraints.maxHeight / totalRows;
              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: constraints.maxWidth / 7 / cellHeight,
                ),
                itemCount: totalGridCells,
                itemBuilder: (context, index) {
                  final int dayOffset = index - daysBefore + 1;
                  final DateTime cellDate = DateTime(
                      selectedDate.year, selectedDate.month, dayOffset);
                  final bool isCurrentMonth =
                      cellDate.month == selectedDate.month;
                  final bool isToday = cellDate.year == DateTime.now().year &&
                      cellDate.month == DateTime.now().month &&
                      cellDate.day == DateTime.now().day;

                  // Get events for this day
                  final dayEvents = events.where((e) {
                    return e.startTime.year == cellDate.year &&
                        e.startTime.month == cellDate.month &&
                        e.startTime.day == cellDate.day;
                  }).toList()
                    ..sort((a, b) => a.startTime.compareTo(b.startTime));

                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        right:
                            BorderSide(color: theme.dividerColor.withAlpha(25)),
                        bottom:
                            BorderSide(color: theme.dividerColor.withAlpha(25)),
                      ),
                      color: isCurrentMonth
                          ? Colors.transparent
                          : theme.dividerColor.withAlpha(5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isToday
                                    ? theme.primaryColor
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                cellDate.day.toString(),
                                style: TextStyle(
                                  color: isToday
                                      ? Colors.white
                                      : (isCurrentMonth
                                          ? theme.textTheme.bodyMedium?.color
                                          : Colors.grey),
                                  fontWeight: isToday
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (isMobile)
                          _buildMobileDayEvents(context, dayEvents)
                        else
                          Expanded(
                              child:
                                  _buildDesktopDayEvents(context, dayEvents)),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopDayEvents(BuildContext context, List<dynamic> dayEvents) {
    if (dayEvents.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double eventHeight = 20.0; // Margin + Padding + Text
          const double moreTextHeight = 16.0;

          int maxEvents = (constraints.maxHeight / eventHeight).floor();
          bool showMore = false;

          if (dayEvents.length > maxEvents) {
            maxEvents = ((constraints.maxHeight - moreTextHeight) / eventHeight)
                .floor();
            showMore = true;
          }

          if (maxEvents < 0) maxEvents = 0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...dayEvents.take(maxEvents).map((e) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: (e.color ?? Theme.of(context).primaryColor)
                        .withAlpha(30),
                    borderRadius: BorderRadius.circular(4),
                    border: Border(
                        left: BorderSide(
                            color: e.color ?? Theme.of(context).primaryColor,
                            width: 2)),
                  ),
                  child: Text(
                    '${e.isAllDay ? '' : '${DateFormat('h:mm').format(e.startTime)} '}${e.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 10,
                        color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
                );
              }),
              if (showMore && dayEvents.length > maxEvents)
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    '+${dayEvents.length - maxEvents} more',
                    style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold),
                  ),
                )
            ],
          );
        },
      ),
    );
  }

  Widget _buildMobileDayEvents(
      BuildContext context, List<CalendarEvent> dayEvents) {
    if (dayEvents.isEmpty) return const SizedBox();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: dayEvents.take(3).map((e) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 1),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: e.color ?? Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
        );
      }).toList(),
    );
  }
}
