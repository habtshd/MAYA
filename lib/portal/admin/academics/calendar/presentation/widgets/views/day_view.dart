import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/providers/calendar_provider.dart';

class DayView extends ConsumerWidget {
  const DayView({super.key, required this.isMobile});
  final bool isMobile;

  static const double _hourHeight = 80.0;
  static const double _timeColWidth = 60.0;
  static const int _startHour = 7;
  static const int _numHours = 15; // 7 AM to 9 PM

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final theme = Theme.of(context);
    final events = ref.read(calendarProvider.notifier).filteredEvents;

    final selectedDate = state.selectedDate;
    final hours = List.generate(_numHours, (i) => i + _startHour);

    final dayEvents = events.where((e) {
      return e.startTime.year == selectedDate.year &&
          e.startTime.month == selectedDate.month &&
          e.startTime.day == selectedDate.day &&
          !e.isAllDay;
    }).toList();

    const double totalHeight = _hourHeight * _numHours;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(color: theme.dividerColor.withAlpha(25))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('EEEE').format(selectedDate),
                  style: const TextStyle(color: Colors.grey)),
              Text(
                DateFormat('MMMM d, yyyy').format(selectedDate),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        // Timeline
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double gridWidth = constraints.maxWidth - _timeColWidth;

              return SingleChildScrollView(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Times column
                    SizedBox(
                      width: _timeColWidth,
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

                    // Grid + Events column
                    SizedBox(
                      width: gridWidth,
                      height: totalHeight,
                      child: Stack(
                        children: [
                          // Grid lines
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: hours.map((hour) {
                              return Container(
                                height: _hourHeight,
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                        color:
                                            theme.dividerColor.withAlpha(40)),
                                    left: BorderSide(
                                        color:
                                            theme.dividerColor.withAlpha(40)),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          // Events overlay
                          ..._buildEventWidgets(
                              context, dayEvents, gridWidth, theme),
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

  List<Widget> _buildEventWidgets(
    BuildContext context,
    List<dynamic> dayEvents,
    double gridWidth,
    ThemeData theme,
  ) {
    if (dayEvents.isEmpty) return [];

    final List<dynamic> sorted = List.from(dayEvents)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    // Build non-overlapping columns
    List<List<dynamic>> columns = [];
    for (var event in sorted) {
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

    final int numCols = columns.length;
    final double eventWidth = (gridWidth - 12) / numCols;
    final List<Widget> widgets = [];

    for (int colIndex = 0; colIndex < columns.length; colIndex++) {
      for (var e in columns[colIndex]) {
        final double top = (e.startTime.hour - _startHour) * _hourHeight +
            (e.startTime.minute / 60.0) * _hourHeight;
        final double durationMin =
            e.endTime.difference(e.startTime).inMinutes.toDouble();
        final double height =
            ((durationMin / 60.0) * _hourHeight).clamp(24.0, double.infinity);

        widgets.add(
          Positioned(
            top: top,
            left: 4 + eventWidth * colIndex,
            width: eventWidth - 4,
            height: height,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (e.color ?? theme.primaryColor).withAlpha(30),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                      color: e.color ?? theme.primaryColor, width: 4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (numCols == 1) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${DateFormat('h:mm a').format(e.startTime)} – ${DateFormat('h:mm a').format(e.endTime)}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                  if (e.description.isNotEmpty && height > 50) ...[
                    const SizedBox(height: 4),
                    Text(
                      e.description,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (height > 90 && e.location.isNotEmpty) ...[
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            e.location,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (e.participants.isNotEmpty && numCols == 1) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.people,
                              size: 13, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${e.participants.length}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }
    }

    return widgets;
  }
}
