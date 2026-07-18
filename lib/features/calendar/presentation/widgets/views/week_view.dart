import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/features/calendar/presentation/providers/calendar_provider.dart';
import '../../../data/models/calendar_event_model.dart';

class WeekView extends ConsumerWidget {
  const WeekView({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final theme = Theme.of(context);
    final events = ref.read(calendarProvider.notifier).filteredEvents;

    final selectedDate = state.selectedDate;
    // Find Sunday of the current week (at midnight)
    final int daysToSubtract = selectedDate.weekday == 7 ? 0 : selectedDate.weekday;
    final DateTime startOfWeek = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    ).subtract(Duration(days: daysToSubtract));

    final hours = List.generate(15, (index) => index + 7); // 7 AM to 9 PM

    return Column(
      children: [
        // Days of week header
        Container(
          padding: const EdgeInsets.only(left: 60, bottom: 8, top: 8),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor.withAlpha(25)))),
          child: Row(
            children: List.generate(7, (index) {
              final date = startOfWeek.add(Duration(days: index));
              final isToday = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
              return Expanded(
                child: Column(
                  children: [
                    Text(DateFormat('EEE').format(date), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isToday ? theme.primaryColor : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        date.day.toString(),
                        style: TextStyle(
                          color: isToday ? Colors.white : theme.textTheme.bodyMedium?.color,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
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
          child: SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Times column
                SizedBox(
                  width: 60,
                  child: Column(
                    children: hours.map((hour) {
                      return SizedBox(
                        height: 60, // Fixed height per hour
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Text(
                            '${hour > 12 ? hour - 12 : hour} ${hour >= 12 ? 'PM' : 'AM'}',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                // Days columns
                Expanded(
                  child: Stack(
                    children: [
                      // Grid lines
                      Column(
                        children: hours.map((hour) {
                          return Container(
                            height: 60,
                            decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor.withAlpha(25)))),
                            child: Row(
                              children: List.generate(7, (index) => Expanded(
                                child: Container(decoration: BoxDecoration(border: Border(left: BorderSide(color: theme.dividerColor.withAlpha(25))))),
                              )),
                            ),
                          );
                        }).toList(),
                      ),
                      // Events overlay
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final double columnWidth = constraints.maxWidth / 7;
                          final List<Widget> eventWidgets = [];
                          
                          final weekEvents = events.where((e) {
                            return e.startTime.isAfter(startOfWeek.subtract(const Duration(days: 1))) && 
                                   e.startTime.isBefore(startOfWeek.add(const Duration(days: 8))) &&
                                   !e.isAllDay;
                          }).toList();
                          
                          // Group by day index
                          final Map<int, List<dynamic>> eventsByDay = {};
                          for (var e in weekEvents) {
                            final int dayIndex = e.startTime.difference(startOfWeek).inDays;
                            if (dayIndex >= 0 && dayIndex < 7) {
                              eventsByDay.putIfAbsent(dayIndex, () => []).add(e);
                            }
                          }

                          for (var dayIndex in eventsByDay.keys) {
                            final dayEvents = eventsByDay[dayIndex]!;
                            dayEvents.sort((a, b) => a.startTime.compareTo(b.startTime));
                            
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
                              if (!placed) {
                                columns.add([event]);
                              }
                            }
                            
                            final int numColumns = columns.isEmpty ? 1 : columns.length;
                            final double eventWidth = (columnWidth - 4) / numColumns;
                            
                            for (int colIndex = 0; colIndex < columns.length; colIndex++) {
                              for (var e in columns[colIndex]) {
                                final double topOffset = (e.startTime.hour - 7) * 60 + e.startTime.minute.toDouble();
                                final double durationMinutes = e.endTime.difference(e.startTime).inMinutes.toDouble();
                                
                                eventWidgets.add(
                                  Positioned(
                                    top: topOffset,
                                    left: (columnWidth * dayIndex) + (eventWidth * colIndex),
                                    width: eventWidth,
                                    height: durationMinutes,
                                    child: Container(
                                      margin: const EdgeInsets.only(left: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: (e.color ?? theme.primaryColor).withAlpha(50),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border(left: BorderSide(color: e.color ?? theme.primaryColor, width: 3)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            e.title,
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: theme.textTheme.bodyMedium?.color),
                                            maxLines: durationMinutes < 30 ? 1 : 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (durationMinutes > 30)
                                            Text(
                                              '${DateFormat('h:mm').format(e.startTime)} - ${DateFormat('h:mm a').format(e.endTime)}',
                                              style: const TextStyle(fontSize: 8, color: Colors.grey),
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
                          
                          return Stack(
                            clipBehavior: Clip.none,
                            children: eventWidgets,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
