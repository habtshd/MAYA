import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/providers/calendar_provider.dart';

class AgendaView extends ConsumerWidget {
  const AgendaView({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final theme = Theme.of(context);
    final events = ref.read(calendarProvider.notifier).filteredEvents;
    
    // Sort all events chronologically
    final sortedEvents = List.of(events)..sort((a, b) => a.startTime.compareTo(b.startTime));
    
    // Only show events from selected date onwards for the agenda
    final upcomingEvents = sortedEvents.where((e) => e.startTime.isAfter(state.selectedDate.subtract(const Duration(days: 1)))).toList();

    if (upcomingEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available, size: 64, color: theme.dividerColor.withAlpha(100)),
            const SizedBox(height: 16),
            Text('No upcoming events found.', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: upcomingEvents.length,
      itemBuilder: (context, index) {
        final event = upcomingEvents[index];
        final bool showDateHeader = index == 0 || 
            upcomingEvents[index - 1].startTime.day != event.startTime.day ||
            upcomingEvents[index - 1].startTime.month != event.startTime.month;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDateHeader) ...[
              if (index != 0) const SizedBox(height: 24),
              Text(
                DateFormat('EEEE, MMMM d, yyyy').format(event.startTime),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor),
              ),
              const SizedBox(height: 12),
              Divider(color: theme.dividerColor.withAlpha(25)),
              const SizedBox(height: 12),
            ],
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor.withAlpha(25)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: event.color ?? theme.primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              event.isAllDay ? 'All Day' : '${DateFormat('h:mm a').format(event.startTime)} - ${DateFormat('h:mm a').format(event.endTime)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (event.color ?? theme.primaryColor).withAlpha(20),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(event.category, style: TextStyle(color: event.color ?? theme.primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        if (event.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(event.description, style: const TextStyle(color: Colors.grey)),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (event.location.isNotEmpty) ...[
                              const Icon(Icons.location_on, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(event.location, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(width: 16),
                            ],
                            if (event.participants.isNotEmpty) ...[
                              const Icon(Icons.people, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text('${event.participants.length} participants', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
