import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/widgets/attendance_command_bar.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/widgets/attendance_overview_panel.dart';
import 'package:maya_flutter/portal/admin/academics/attendance/presentation/widgets/attendance_action_list.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(24, isMobile ? 24 : 32, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: AttendanceCommandBar(isMobile: isMobile),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: AttendanceOverviewPanel(isMobile: isMobile),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                sliver: SliverToBoxAdapter(
                  child: AttendanceActionList(isMobile: isMobile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
