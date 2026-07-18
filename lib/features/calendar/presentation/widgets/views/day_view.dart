import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/features/calendar/presentation/providers/calendar_provider.dart';

class DayView extends ConsumerWidget {
  const DayView({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final theme = Theme.of(context);
    final events = ref.read(calendarProvider.notifier).filteredEvents;

    final selectedDate = state.selectedDate;
    final hours = List.generate(15, (index) => index + 7); // 7 AM to 9 PM

    // Get today's non-all-day events
    final dayEvents = events.where((e) {
      return e.startTime.year == selectedDate.year && 
             e.startTime.month == selectedDate.month && 
             e.startTime.day == selectedDate.day &&
             !e.isAllDay;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor.withAlpha(25)))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('EEEE').format(selectedDate), style: const TextStyle(color: Colors.grey)),
              Text(DateFormat('MMMM d, yyyy').format(selectedDate), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        // Timeline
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
                        height: 80, // Taller slots for day view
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
                // Event column
                Expanded(
                  child: Stack(
                    children: [
                      // Grid lines
                      Column(
                        children: hours.map((hour) {
                          return Container(
                            height: 80,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: theme.dividerColor.withAlpha(25)),
                                left: BorderSide(color: theme.dividerColor.withAlpha(25)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      // Events overlay
                      ...dayEvents.map((e) {
                        final double topOffset = (e.startTime.hour - 7) * 80 + (e.startTime.minute / 60) * 80;
                        final double durationMinutes = e.endTime.difference(e.startTime).inMinutes.toDouble();
                        final double height = (durationMinutes / 60) * 80;
                        
                        return Positioned(
                          top: topOffset,
                          left: 10,
                          right: 20,
                          height: height,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (e.color ?? theme.primaryColor).withAlpha(30),
                              borderRadius: BorderRadius.circular(8),
                              border: Border(left: BorderSide(color: e.color ?? theme.primaryColor, width: 4)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      e.title,
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: theme.textTheme.bodyMedium?.color),
                                    ),
                                    Text(
                                      '${DateFormat('h:mm a').format(e.startTime)} - ${DateFormat('h:mm a').format(e.endTime)}',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                if (e.description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(e.description, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ],
                                const Spacer(),
                                Row(
                                  children: [
                                    if (e.location.isNotEmpty) ...[
                                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(e.location, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      const SizedBox(width: 16),
                                    ],
                                    if (e.participants.isNotEmpty) ...[
                                      const Icon(Icons.people, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text('${e.participants.length} participants', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ],
                                )
                              ],
                            ),
                          ),
                        );
                      }),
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
