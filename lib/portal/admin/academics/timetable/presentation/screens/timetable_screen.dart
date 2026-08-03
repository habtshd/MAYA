import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/presentation/providers/timetable_provider.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/timetable_model.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/presentation/widgets/add_session_dialog.dart';

class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, theme, isMobile),
                      const SizedBox(height: 24),
                      _buildFilters(ref, theme, isMobile),
                      const SizedBox(height: 24),
                      _buildTimetableGrid(ref, theme, isMobile),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Timetable',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                  'Manage class, teacher, and room schedules without conflicts.',
                  style:
                      theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
        if (!isMobile)
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.print, size: 18),
                label: const Text('Print'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddSessionDialog(),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Session'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildFilters(WidgetRef ref, ThemeData theme, bool isMobile) {
    final viewMode = ref.watch(timetableViewModeProvider);
    final selectedEntity = ref.watch(timetableSelectedEntityProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('View By: ',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              ToggleButtons(
                isSelected: ['Class', 'Teacher', 'Room']
                    .map((e) => e == viewMode)
                    .toList(),
                onPressed: (index) {
                  final modes = ['Class', 'Teacher', 'Room'];
                  ref.read(timetableViewModeProvider.notifier).state =
                      modes[index];
                  // Reset selected entity with a default for each mode
                  if (modes[index] == 'Class') {
                    ref.read(timetableSelectedEntityProvider.notifier).state =
                        'Grade 6A';
                  }
                  if (modes[index] == 'Teacher') {
                    ref.read(timetableSelectedEntityProvider.notifier).state =
                        'TCH-001';
                  }
                  if (modes[index] == 'Room') {
                    ref.read(timetableSelectedEntityProvider.notifier).state =
                        'Room 101';
                  }
                },
                borderRadius: BorderRadius.circular(8),
                constraints: const BoxConstraints(minHeight: 36, minWidth: 80),
                children: const [
                  Text('Class'),
                  Text('Teacher'),
                  Text('Room'),
                ],
              ),
            ],
          ),
          Container(height: 36, width: 1, color: theme.dividerColor),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedEntity,
              hint: const Text('Select...'),
              items: _getOptionsForViewMode(viewMode)
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  ref.read(timetableSelectedEntityProvider.notifier).state =
                      val;
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getOptionsForViewMode(String mode) {
    // In a real app, these would come from the respective providers.
    if (mode == 'Class') return ['Grade 6A', 'Grade 6B', 'Grade 7A'];
    if (mode == 'Teacher') return ['TCH-001', 'TCH-002', 'TCH-003'];
    if (mode == 'Room') return ['Room 101', 'Room 102', 'Lab 1', 'Cafeteria'];
    return [];
  }

  Widget _buildTimetableGrid(WidgetRef ref, ThemeData theme, bool isMobile) {
    final sessions = ref.watch(filteredTimetableProvider);
    final isLoading = ref.watch(timetableProvider).isLoading;

    if (isLoading) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(48), child: CircularProgressIndicator()));
    }

    if (sessions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(48),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor.withAlpha(25))),
        child: Column(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 64, color: theme.dividerColor),
            const SizedBox(height: 16),
            Text('No sessions scheduled',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('There are no sessions for the selected entity.',
                style:
                    theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          ],
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: constraints.maxWidth > 800 ? constraints.maxWidth : 800,
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTimeColumn(theme),
                ...List.generate(
                    5, (index) => _buildDayColumn(index + 1, sessions, theme)),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTimeColumn(ThemeData theme) {
    final times = [
      '08:00',
      '09:00',
      '10:00',
      '11:00',
      '12:00',
      '13:00',
      '14:00'
    ];
    return SizedBox(
      width: 80,
      child: Column(
        children: [
          Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(color: theme.dividerColor.withAlpha(25)),
                    right:
                        BorderSide(color: theme.dividerColor.withAlpha(25)))),
            child: const Text('Time',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ...times.map((time) => Container(
                height: 100, // Fixed height per hour slot
                alignment: Alignment.topCenter,
                padding: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                    border: Border(
                        bottom:
                            BorderSide(color: theme.dividerColor.withAlpha(25)),
                        right: BorderSide(
                            color: theme.dividerColor.withAlpha(25)))),
                child: Text(time,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              )),
        ],
      ),
    );
  }

  Widget _buildDayColumn(
      int day, List<TimetableSession> sessions, ThemeData theme) {
    final dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final daySessions = sessions.where((s) => s.dayOfWeek == day).toList();

    return Expanded(
      child: Container(
        decoration: BoxDecoration(
            border: Border(
                right: BorderSide(color: theme.dividerColor.withAlpha(25)))),
        child: Column(
          children: [
            Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  border: Border(
                      bottom:
                          BorderSide(color: theme.dividerColor.withAlpha(25)))),
              child: Text(dayNames[day - 1],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            SizedBox(
              height: 700, // 7 hours * 100 height
              child: Stack(
                children: daySessions.map((session) {
                  // Calculate position based on time (08:00 = 0 offset)
                  final startParts = session.startTime.split(':');
                  final startHour = int.parse(startParts[0]) - 8;
                  final startMin = int.parse(startParts[1]);
                  final topOffset = (startHour * 100) + (startMin / 60 * 100);

                  final endParts = session.endTime.split(':');
                  final durationMins =
                      ((int.parse(endParts[0]) * 60 + int.parse(endParts[1])) -
                          (int.parse(startParts[0]) * 60 + startMin));
                  final height = (durationMins / 60) * 100;

                  return Positioned(
                    top: topOffset,
                    left: 4,
                    right: 4,
                    height: height,
                    child: _buildSessionCard(session, theme),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCard(session, ThemeData theme) {
    Color bgColor;
    Color textColor;

    if (session.type == 'Break') {
      bgColor = Colors.grey.withAlpha(20);
      textColor = Colors.grey.shade600;
    } else if (session.type == 'Lab') {
      bgColor = const Color(0xFF3B82F6).withAlpha(20);
      textColor = const Color(0xFF3B82F6);
    } else {
      bgColor = AppTheme.primaryColor.withAlpha(20);
      textColor = AppTheme.primaryColor;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textColor.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(session.subjectId,
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 12, color: textColor),
              overflow: TextOverflow.ellipsis),
          if (session.type != 'Break') ...[
            const SizedBox(height: 2),
            Text('${session.startTime} - ${session.endTime}',
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(session.roomId,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w500)),
                Text(session.teacherId,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w500)),
              ],
            ),
          ] else ...[
            Text('${session.startTime} - ${session.endTime}',
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ]
        ],
      ),
    );
  }
}
