import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/providers/calendar_provider.dart';

class WeekView extends ConsumerWidget {
  const WeekView({super.key, required this.isMobile});
  final bool isMobile;

  static const double _hourHeight = 60.0;
  static const double _timeColWidth = 60.0;
  static const int _startHour = 7;
  static const int _numHours = 15; // 7 AM to 9 PM

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final theme = Theme.of(context);
    final events = ref.read(calendarProvider.notifier).filteredEvents;

    final selectedDate = state.selectedDate;

    // Find Sunday of the current week (at midnight)
    final int daysToSubtract =
        selectedDate.weekday == 7 ? 0 : selectedDate.weekday;
    final DateTime startOfWeek = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    ).subtract(Duration(days: daysToSubtract));

    final hours = List.generate(_numHours, (i) => i + _startHour);
    const double totalHeight = _hourHeight * _numHours;

    return Column(
      children: [
        // Days of week header
        Container(
          padding:
              const EdgeInsets.only(left: _timeColWidth, bottom: 8, top: 8),
          decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(color: theme.dividerColor.withAlpha(40))),
          ),
          child: Row(
            children: List.generate(7, (index) {
              final date = startOfWeek.add(Duration(days: index));
              final isToday = date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      DateFormat('EEE').format(date),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color:
                            isToday ? theme.primaryColor : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        date.day.toString(),
                        style: TextStyle(
                          color: isToday
                              ? Colors.white
                              : theme.textTheme.bodyMedium?.color,
                          fontWeight:
                              isToday ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),

        // Timeline Grid
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double gridWidth = constraints.maxWidth - _timeColWidth;
              final double columnWidth = gridWidth / 7;

              // Build event widgets
              final weekEvents = events.where((e) {
                return e.startTime.isAfter(
                        startOfWeek.subtract(const Duration(days: 1))) &&
                    e.startTime
                        .isBefore(startOfWeek.add(const Duration(days: 8))) &&
                    !e.isAllDay;
              }).toList();

              final Map<int, List<dynamic>> eventsByDay = {};
              for (var e in weekEvents) {
                final int dayIndex = e.startTime.difference(startOfWeek).inDays;
                if (dayIndex >= 0 && dayIndex < 7) {
                  eventsByDay.putIfAbsent(dayIndex, () => []).add(e);
                }
              }

              final List<Widget> eventWidgets = [];
              for (var dayIndex in eventsByDay.keys) {
                final dayEvents = eventsByDay[dayIndex]!
                  ..sort((a, b) => a.startTime.compareTo(b.startTime));

                List<List<dynamic>> columns = [];
                for (var event in dayEvents) {
                  bool placed = false;
                  for (var column in columns) {
                    if (!column.last.endTime.isAfter(event.startTime)) {
                      column.add(event);
                      placed = true;
                      break;
                    }
                  }
                  if (!placed) columns.add([event]);
                }

                final int numCols = columns.isEmpty ? 1 : columns.length;
                final double eventWidth = (columnWidth - 4) / numCols;

                for (int colIndex = 0; colIndex < columns.length; colIndex++) {
                  for (var e in columns[colIndex]) {
                    final double top =
                        (e.startTime.hour - _startHour) * _hourHeight +
                            e.startTime.minute.toDouble();
                    final double durationMin =
                        e.endTime.difference(e.startTime).inMinutes.toDouble();
                    final double height =
                        durationMin.clamp(20.0, double.infinity);

                    eventWidgets.add(
                      Positioned(
                        top: top,
                        left:
                            (columnWidth * dayIndex) + (eventWidth * colIndex),
                        width: eventWidth,
                        height: height,
                        child: Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color:
                                (e.color ?? theme.primaryColor).withAlpha(50),
                            borderRadius: BorderRadius.circular(4),
                            border: Border(
                                left: BorderSide(
                                    color: e.color ?? theme.primaryColor,
                                    width: 3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.title,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                    color: theme.textTheme.bodyMedium?.color),
                                maxLines: durationMin < 30 ? 1 : 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (durationMin > 30)
                                Text(
                                  '${DateFormat('h:mm').format(e.startTime)} - ${DateFormat('h:mm a').format(e.endTime)}',
                                  style: const TextStyle(
                                      fontSize: 8, color: Colors.grey),
                                  maxLines: 1,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                }
              }

              return SingleChildScrollView(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Times column — explicit height so scroll content is sized
                    SizedBox(
                      width: _timeColWidth,
                      height: totalHeight,
                      child: Column(
                        children: hours.map((hour) {
                          return SizedBox(
                            height: _hourHeight,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Text(
                                '${hour > 12 ? hour - 12 : hour} ${hour >= 12 ? 'PM' : 'AM'}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // Grid + Events — explicit width & height avoids collapse
                    SizedBox(
                      width: gridWidth,
                      height: totalHeight,
                      child: Stack(
                        children: [
                          // Grid lines
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: hours.map((hour) {
                              return SizedBox(
                                height: _hourHeight,
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: List.generate(7, (index) {
                                    return Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                                color: theme.dividerColor
                                                    .withAlpha(40)),
                                            left: BorderSide(
                                                color: theme.dividerColor
                                                    .withAlpha(40)),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              );
                            }).toList(),
                          ),

                          // Events overlay
                          ...eventWidgets,
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
