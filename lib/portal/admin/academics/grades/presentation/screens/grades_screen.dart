import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/widgets/grades_academic_header.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/widgets/grades_analytics_dashboard.dart';
import 'package:maya_flutter/portal/admin/academics/grades/presentation/widgets/grades_gradebook_matrix.dart';

class GradesScreen extends ConsumerStatefulWidget {
  const GradesScreen({super.key});

  @override
  ConsumerState<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends ConsumerState<GradesScreen> {
  bool _showAnalytics = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: GradesAcademicHeader(isMobile: isMobile)),
                  if (!isMobile)
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            setState(() => _showAnalytics = !_showAnalytics),
                        icon: Icon(_showAnalytics
                            ? Icons.table_chart
                            : Icons.analytics),
                        label: Text(_showAnalytics
                            ? 'Show Gradebook'
                            : 'View Analytics'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.surface,
                          foregroundColor: theme.primaryColor,
                          side: BorderSide(color: theme.primaryColor),
                        ),
                      ),
                    ),
                ],
              ),
              if (isMobile) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _showAnalytics = !_showAnalytics),
                  icon: Icon(
                      _showAnalytics ? Icons.table_chart : Icons.analytics),
                  label: Text(
                      _showAnalytics ? 'Show Gradebook' : 'View Analytics'),
                ),
              ],
              const SizedBox(height: 24),
              Expanded(
                child: _showAnalytics
                    ? const SingleChildScrollView(
                        child: GradesAnalyticsDashboard(isMobile: false))
                    : GradesGradebookMatrix(isMobile: isMobile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
