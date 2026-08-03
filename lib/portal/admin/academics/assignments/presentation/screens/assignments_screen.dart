import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/widgets/assignments_workflow_header.dart';
import 'package:maya_flutter/portal/admin/academics/assignments/presentation/widgets/assignments_workflow_board.dart';

class AssignmentsScreen extends ConsumerWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
              maxWidth: 1600), // Slightly wider for Kanban board
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(24, isMobile ? 24 : 32, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: AssignmentsWorkflowHeader(isMobile: isMobile),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                sliver: SliverToBoxAdapter(
                  child: AssignmentsWorkflowBoard(isMobile: isMobile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
