import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/providers/academics_provider.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/screens/widgets/tabs/overview_tab.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/screens/widgets/tabs/curriculum_tab.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/screens/widgets/tabs/subjects_tab.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/screens/widgets/tabs/assessments_tab.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/screens/widgets/tabs/grading_tab.dart';
import 'package:maya_flutter/portal/admin/people/teachers/academics/presentation/screens/widgets/tabs/performance_tab.dart';

class AcademicsScreen extends ConsumerStatefulWidget {
  const AcademicsScreen({super.key});

  @override
  ConsumerState<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends ConsumerState<AcademicsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: _buildHeader(theme, isMobile),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildContextSelectors(theme, isMobile),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildOverviewCards(theme, isMobile),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: AppTheme.primaryColor,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppTheme.primaryColor,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Curriculum'),
                    Tab(text: 'Subjects'),
                    Tab(text: 'Assessments'),
                    Tab(text: 'Grading'),
                    Tab(text: 'Performance'),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    AcademicsOverviewTab(),
                    AcademicsCurriculumTab(),
                    AcademicsSubjectsTab(),
                    AcademicsAssessmentsTab(),
                    AcademicsGradingTab(),
                    AcademicsPerformanceTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Academics',
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              'Manage academic structure and performance',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
          ],
        ),
        if (!isMobile)
          ElevatedButton.icon(
            onPressed: () => context.push('/academics/add'),
            icon: const Icon(Icons.add),
            label: const Text('Add Academic Item'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
      ],
    );
  }

  Widget _buildContextSelectors(ThemeData theme, bool isMobile) {
    final yearsAsync = ref.watch(academicYearsProvider);
    final termsAsync = ref.watch(academicTermsProvider);
    final selectedYear = ref.watch(selectedYearIdProvider);
    final selectedTerm = ref.watch(selectedTermIdProvider);

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        // Year Dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              const Text('Academic Year',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(width: 12),
              yearsAsync.when(
                data: (years) => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedYear,
                    hint: const Text('Select Year'),
                    items: years
                        .map((y) => DropdownMenuItem(
                            value: y.id,
                            child: Text(y.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold))))
                        .toList(),
                    onChanged: (val) {
                      ref.read(selectedYearIdProvider.notifier).state = val;
                    },
                  ),
                ),
                loading: () => const SizedBox(
                    width: 100,
                    height: 48,
                    child: Center(
                        child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2)))),
                error: (_, __) => const Text('Error loading years'),
              ),
            ],
          ),
        ),
        // Term Dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.view_timeline_outlined,
                  size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              const Text('Term',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(width: 12),
              termsAsync.when(
                data: (terms) => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedTerm,
                    hint: const Text('Select Term'),
                    items: terms
                        .map((t) => DropdownMenuItem(
                            value: t.id,
                            child: Text(t.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold))))
                        .toList(),
                    onChanged: (val) {
                      ref.read(selectedTermIdProvider.notifier).state = val;
                    },
                  ),
                ),
                loading: () => const SizedBox(
                    width: 100,
                    height: 48,
                    child: Center(
                        child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2)))),
                error: (_, __) => const Text('Error loading terms'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCards(ThemeData theme, bool isMobile) {
    final summaryAsync = ref.watch(academicSummaryProvider);

    return summaryAsync.when(
      data: (summary) {
        final cards = [
          _buildSummaryMetric(
              'Classes', summary.classesCount.toString(), theme),
          _buildSummaryMetric(
              'Grade Levels', summary.gradesCount.toString(), theme),
          _buildSummaryMetric(
              'Subjects', summary.subjectsCount.toString(), theme),
          _buildSummaryMetric(
              'Academic Terms', summary.termsCount.toString(), theme),
        ];

        if (isMobile) {
          return Column(
            children: [
              Row(children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 16),
                Expanded(child: cards[1])
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: cards[2]),
                const SizedBox(width: 16),
                Expanded(child: cards[3])
              ]),
            ],
          );
        }

        return Row(
          children: cards
              .map((c) => Expanded(
                  child: Padding(
                      padding: const EdgeInsets.only(right: 16), child: c)))
              .toList(),
        );
      },
      loading: () => const Center(
          child: Padding(
              padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSummaryMetric(String title, String value, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
        ],
      ),
    );
  }
}
