import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/providers/calendar_provider.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/calendar_toolbar.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/calendar_side_panel.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/views/month_view.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/views/week_view.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/views/day_view.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/views/agenda_view.dart';
import 'package:maya_flutter/portal/admin/academics/calendar/presentation/widgets/dialogs/create_event_sheet.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;
    final state = ref.watch(calendarProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CalendarToolbar(isMobile: isMobile),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildActiveView(state.activeView, isMobile),
                      ),
                      if (!isMobile)
                        const CalendarSidePanel(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: isMobile
          ? FloatingActionButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const CreateEventSheet(),
                );
              },
              backgroundColor: theme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildActiveView(CalendarViewType type, bool isMobile) {
    switch (type) {
      case CalendarViewType.month:
        return MonthView(isMobile: isMobile);
      case CalendarViewType.week:
        return WeekView(isMobile: isMobile);
      case CalendarViewType.day:
        return DayView(isMobile: isMobile);
      case CalendarViewType.agenda:
        return AgendaView(isMobile: isMobile);
    }
  }
}
