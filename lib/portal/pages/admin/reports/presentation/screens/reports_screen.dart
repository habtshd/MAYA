import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/pages/admin/reports/presentation/providers/reports_provider.dart';
import 'package:maya_flutter/portal/pages/admin/reports/data/models/report_model.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _tabs = const [
    'All',
    'Academic',
    'Attendance',
    'Student',
    'Therapy',
    'Custom'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref
            .read(reportsProvider.notifier)
            .setTypeFilter(_tabs[_tabController.index]);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportsProvider);
    final theme = Theme.of(context);
    final maya = theme.extension<MayaColors>()!;
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final reports = ref.read(reportsProvider.notifier).filteredReports;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, theme, maya, state, isDesktop),
            _buildTabBar(theme),
            Expanded(
              child: state.isLoading
                  ? _buildLoadingSkeleton(theme)
                  : state.error != null
                      ? _buildError(theme, state.error!)
                      : reports.isEmpty
                          ? _buildEmptyState(theme, maya)
                          : isDesktop
                              ? _buildDesktopTable(
                                  context, theme, maya, reports)
                              : _buildMobileList(context, theme, maya, reports),
            ),
          ],
        ),
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
              onPressed: () => _showGenerateDialog(context),
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_chart_outlined),
              label: const Text('Generate'),
            )
          : null,
    );
  }

  // ── HEADER & ANALYTICS BANNER ───────────────────────────────────────────
  Widget _buildHeader(BuildContext context, ThemeData theme, MayaColors maya,
      ReportsState state, bool isDesktop) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Title Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.insights_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Reports & Analytics Hub',
                            style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5)),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF3B82F6).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('AI-ENHANCED',
                              style: TextStyle(
                                  color: Color(0xFF3B82F6),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.6)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                        'Generate real-time academic, attendance, and institution analytics',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.6))),
                  ],
                ),
              ),
              if (isDesktop) ...[
                _buildStatusFilterDropdown(theme),
                const SizedBox(width: 12),
                _buildGradeFilterDropdown(theme),
                const SizedBox(width: 14),
                ElevatedButton.icon(
                  onPressed: () => _showGenerateDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    elevation: 3,
                    shadowColor: const Color(0xFF3B82F6).withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: state.isGenerating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('Generate Report',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          // KPI Overview Cards
          _buildAnalyticsSummaryCards(theme, isDesktop),
          const SizedBox(height: 18),

          // Quick Generate Carousel / Templates
          _buildQuickGenerateBar(context, theme),
          const SizedBox(height: 18),

          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText:
                  'Search reports by title, student name, or grade scope…',
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 20, color: Color(0xFF3B82F6)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(reportsProvider.notifier).setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: theme.scaffoldBackgroundColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              isDense: true,
            ),
            onChanged: (v) =>
                ref.read(reportsProvider.notifier).setSearchQuery(v),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSummaryCards(ThemeData theme, bool isDesktop) {
    final cards = [
      const _KPIBannerCard(
        title: 'Generated This Term',
        value: '142',
        subtext: '+18% from last term',
        icon: Icons.assessment_outlined,
        accentColor: Color(0xFF3B82F6),
      ),
      const _KPIBannerCard(
        title: 'Ready for Download',
        value: '138',
        subtext: 'Instant PDF / Excel',
        icon: Icons.check_circle_outline,
        accentColor: Color(0xFF10B981),
      ),
      const _KPIBannerCard(
        title: 'Scheduled Automation',
        value: '4 Active',
        subtext: 'Weekly & Monthly jobs',
        icon: Icons.schedule_rounded,
        accentColor: Color(0xFF8B5CF6),
      ),
      const _KPIBannerCard(
        title: 'Most Requested',
        value: 'Academic',
        subtext: 'Grade transcripts & GPA',
        icon: Icons.school_outlined,
        accentColor: Color(0xFFF59E0B),
      ),
    ];

    if (isDesktop) {
      return Row(
        children: cards
            .map((c) => Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(right: 12), child: c)))
            .toList(),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: cards,
    );
  }

  Widget _buildQuickGenerateBar(BuildContext context, ThemeData theme) {
    final templates = [
      {
        'title': 'Term Grade Summary',
        'desc': 'Comprehensive class grade averages',
        'icon': Icons.grade_outlined,
        'type': 'Academic'
      },
      {
        'title': 'Weekly Truancy Log',
        'desc': 'Unexcused absences & tardiness',
        'icon': Icons.co_present_outlined,
        'type': 'Attendance'
      },
      {
        'title': 'IEP & SEN Progress',
        'desc': 'Special needs intervention summary',
        'icon': Icons.psychology_outlined,
        'type': 'Therapy'
      },
      {
        'title': 'Parent Conference Pack',
        'desc': 'Individual student portfolio digest',
        'icon': Icons.folder_shared_outlined,
        'type': 'Student'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.flash_on_rounded,
                size: 16, color: Color(0xFFF59E0B)),
            const SizedBox(width: 6),
            Text('Quick Generate Templates',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: templates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) {
              final t = templates[i];
              return InkWell(
                onTap: () => _showGenerateDialogWithPreset(
                    context, t['type'] as String, t['title'] as String),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(t['icon'] as IconData,
                            color: const Color(0xFF3B82F6), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(t['title'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(t['desc'] as String,
                                style: TextStyle(
                                    fontSize: 10,
                                    color: theme.textTheme.bodySmall?.color
                                        ?.withValues(alpha: 0.6)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showGenerateDialogWithPreset(
      BuildContext context, String presetType, String presetTitle) {
    _showGenerateDialog(context,
        initialType: presetType, initialTitle: presetTitle);
  }

  Widget _buildStatusFilterDropdown(ThemeData theme) {
    final state = ref.watch(reportsProvider);
    const statuses = [
      'All Statuses',
      'Ready',
      'Pending',
      'Processing',
      'Failed'
    ];
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: state.statusFilter,
        isDense: true,
        borderRadius: BorderRadius.circular(8),
        items: statuses
            .map((s) => DropdownMenuItem(
                value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) =>
            ref.read(reportsProvider.notifier).setStatusFilter(v!),
      ),
    );
  }

  Widget _buildGradeFilterDropdown(ThemeData theme) {
    final state = ref.watch(reportsProvider);
    const grades = [
      'All Grades',
      'Early Years',
      'Grade 2',
      'Grade 3',
      'Grade 5',
      'Grade 6',
      'Grade 7',
      'Grade 8'
    ];
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: state.gradeFilter,
        isDense: true,
        borderRadius: BorderRadius.circular(8),
        items: grades
            .map((g) => DropdownMenuItem(
                value: g, child: Text(g, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) => ref.read(reportsProvider.notifier).setGradeFilter(v!),
      ),
    );
  }

  // ── TAB BAR ─────────────────────────────────────────────────────────────
  Widget _buildTabBar(ThemeData theme) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor:
            theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
        indicator: BoxDecoration(
          color: const Color(0xFF3B82F6),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 18),
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: _tabs.map((t) => Tab(height: 36, text: t)).toList(),
      ),
    );
  }

  // ── DESKTOP TABLE ────────────────────────────────────────────────────────
  Widget _buildDesktopTable(BuildContext context, ThemeData theme,
      MayaColors maya, List<ReportModel> reports) {
    final dateFormat = DateFormat('MMM d, yyyy');
    return MayaFadeSlideIn(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1300),
            child: Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.15)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 960),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                          theme.scaffoldBackgroundColor),
                      showCheckboxColumn: false,
                      dataRowMaxHeight: 74,
                      dataRowMinHeight: 60,
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(
                            label: Text('Report Document',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Category Type',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Target Scope',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Generated By',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Date & Time',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Status',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Actions',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: reports.asMap().entries.map((entry) {
                        final i = entry.key;
                        final r = entry.value;
                        return DataRow(
                          color: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.hovered)) {
                              return const Color(0xFF3B82F6)
                                  .withValues(alpha: 0.05);
                            }
                            return i.isEven
                                ? Colors.transparent
                                : theme.scaffoldBackgroundColor
                                    .withValues(alpha: 0.5);
                          }),
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3B82F6)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                        Icons.picture_as_pdf_rounded,
                                        color: Color(0xFF3B82F6),
                                        size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(r.title,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 2),
                                        if (r.studentName.isNotEmpty)
                                          Text('Student: ${r.studentName}',
                                              style: TextStyle(
                                                  color: theme.textTheme
                                                      .bodySmall?.color
                                                      ?.withValues(alpha: 0.6),
                                                  fontSize: 11))
                                        else if (r.description.isNotEmpty)
                                          Text(r.description,
                                              style: TextStyle(
                                                  color: theme.textTheme
                                                      .bodySmall?.color
                                                      ?.withValues(alpha: 0.6),
                                                  fontSize: 11),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(_buildTypeChip(r.type)),
                            DataCell(Text(
                                r.grade.isEmpty ? 'All Institution' : r.grade,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500))),
                            DataCell(Row(
                              children: [
                                CircleAvatar(
                                  radius: 11,
                                  backgroundColor: const Color(0xFF3B82F6)
                                      .withValues(alpha: 0.2),
                                  child: Text(
                                      r.generatedBy.isNotEmpty
                                          ? r.generatedBy[0]
                                          : 'A',
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF3B82F6),
                                          fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 6),
                                Text(r.generatedBy,
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            )),
                            DataCell(Text(dateFormat.format(r.createdAt),
                                style: const TextStyle(fontSize: 12))),
                            DataCell(_buildStatusChip(r.status)),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (r.status == 'Ready') ...[
                                    Tooltip(
                                      message: 'Download PDF',
                                      child: IconButton(
                                        icon: const Icon(Icons.download_rounded,
                                            size: 18),
                                        onPressed: () => _showSnack(
                                            context, 'Downloading ${r.title}…'),
                                        color: const Color(0xFF3B82F6),
                                        splashRadius: 18,
                                      ),
                                    ),
                                    Tooltip(
                                      message: 'Print Report',
                                      child: IconButton(
                                        icon: const Icon(Icons.print_outlined,
                                            size: 18),
                                        onPressed: () => _showSnack(
                                            context, 'Preparing print view…'),
                                        color: theme.textTheme.bodyMedium?.color
                                            ?.withValues(alpha: 0.7),
                                        splashRadius: 18,
                                      ),
                                    ),
                                  ],
                                  Tooltip(
                                    message: 'View Full Analysis',
                                    child: IconButton(
                                      icon: const Icon(
                                          Icons.open_in_new_rounded,
                                          size: 18),
                                      onPressed: () =>
                                          _showReportDetail(context, r),
                                      color: const Color(0xFF10B981),
                                      splashRadius: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── MOBILE LIST ──────────────────────────────────────────────────────────
  Widget _buildMobileList(BuildContext context, ThemeData theme,
      MayaColors maya, List<ReportModel> reports) {
    final dateFormat = DateFormat('MMM d, yyyy');
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final r = reports[i];
        return MayaFadeSlideIn(
          delay: Duration(milliseconds: i * 40),
          child: MayaHoverCard(
            child: GestureDetector(
              onTap: () => _showReportDetail(context, r),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.15)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildTypeChip(r.type),
                        const Spacer(),
                        _buildStatusChip(r.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF3B82F6).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.picture_as_pdf_rounded,
                              color: Color(0xFF3B82F6), size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              if (r.studentName.isNotEmpty)
                                Text('Student: ${r.studentName}',
                                    style: TextStyle(
                                        color: theme.textTheme.bodySmall?.color
                                            ?.withValues(alpha: 0.6),
                                        fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(color: theme.dividerColor.withValues(alpha: 0.1)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 12,
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(dateFormat.format(r.createdAt),
                            style: TextStyle(
                                fontSize: 11,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.6))),
                        const SizedBox(width: 12),
                        Icon(Icons.person_outline,
                            size: 12,
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(r.generatedBy,
                            style: TextStyle(
                                fontSize: 11,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.6))),
                        const Spacer(),
                        if (r.status == 'Ready')
                          GestureDetector(
                            onTap: () => _showSnack(context, 'Downloading…'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B82F6)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.download_rounded,
                                      size: 14, color: Color(0xFF3B82F6)),
                                  SizedBox(width: 4),
                                  Text('PDF',
                                      style: TextStyle(
                                          color: Color(0xFF3B82F6),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── CHIPS ────────────────────────────────────────────────────────────────
  Widget _buildTypeChip(String type) {
    final colors = {
      'Academic': const Color(0xFF3B82F6),
      'Attendance': const Color(0xFF8B5CF6),
      'Student': const Color(0xFF10B981),
      'Therapy': const Color(0xFFF59E0B),
      'Custom': const Color(0xFFEC4899),
    };
    final color = colors[type] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(type,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Widget _buildStatusChip(String status) {
    final Map<String, Color> colors = {
      'Ready': const Color(0xFF10B981),
      'Pending': const Color(0xFFF59E0B),
      'Processing': const Color(0xFF3B82F6),
      'Failed': const Color(0xFFEF4444),
    };
    final color = colors[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(status.toUpperCase(),
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 0.5)),
        ],
      ),
    );
  }

  // ── LOADING SKELETON ─────────────────────────────────────────────────────
  Widget _buildLoadingSkeleton(ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: 6,
      itemBuilder: (_, i) => _SkeletonRow(theme: theme),
    );
  }

  // ── EMPTY STATE ──────────────────────────────────────────────────────────
  Widget _buildEmptyState(ThemeData theme, MayaColors maya) {
    return Center(
      child: MayaFadeSlideIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bar_chart_rounded,
                  size: 48, color: Color(0xFF3B82F6)),
            ),
            const SizedBox(height: 20),
            Text('No analytical reports found',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                'Try adjusting your search query, filters, or generate a new report.',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }

  // ── ERROR STATE ──────────────────────────────────────────────────────────
  Widget _buildError(ThemeData theme, String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
          const SizedBox(height: 16),
          Text('Failed to load reports',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: const Color(0xFFEF4444))),
          const SizedBox(height: 8),
          Text(error,
              style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.read(reportsProvider.notifier).fetchReports(),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // ── GENERATE DIALOG ──────────────────────────────────────────────────────
  void _showGenerateDialog(BuildContext context,
      {String? initialType, String? initialTitle}) {
    String selectedType = initialType ?? 'Academic';
    String selectedGrade = 'All Grades';
    final titleController = TextEditingController(text: initialTitle ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add_chart_outlined,
                    color: Color(0xFF3B82F6), size: 20),
              ),
              const SizedBox(width: 12),
              const Text('Generate New Report',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Report Title',
                    hintText: 'e.g. End of Term Academic Summary',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Report Category',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                  items: [
                    'Academic',
                    'Attendance',
                    'Student',
                    'Therapy',
                    'Custom'
                  ]
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setDState(() => selectedType = v!),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedGrade,
                  decoration: InputDecoration(
                    labelText: 'Target Scope / Grade',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                  items: [
                    'All Grades',
                    'Early Years',
                    'Grade 2',
                    'Grade 3',
                    'Grade 5',
                    'Grade 6',
                    'Grade 7',
                    'Grade 8'
                  ]
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setDState(() => selectedGrade = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('Generate Report',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                Navigator.pop(ctx);
                await ref.read(reportsProvider.notifier).generateReport(
                      type: selectedType,
                      grade: selectedGrade,
                      title: titleController.text.isEmpty
                          ? '$selectedType Report – $selectedGrade'
                          : titleController.text,
                    );
                if (context.mounted) {
                  _showSnack(context, 'Report generation started…');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── REPORT DETAIL SHEET ──────────────────────────────────────────────────
  void _showReportDetail(BuildContext context, ReportModel r) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('MMMM d, yyyy · HH:mm');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.60,
        maxChildSize: 0.88,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTypeChip(r.type),
                  const Spacer(),
                  _buildStatusChip(r.status),
                ],
              ),
              const SizedBox(height: 14),
              Text(r.title,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              if (r.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(r.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.7))),
              ],
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.15)),
                ),
                child: Column(
                  children: [
                    _detailRow(theme, Icons.calendar_today_outlined,
                        'Created Date', dateFormat.format(r.createdAt)),
                    _detailRow(theme, Icons.person_outline, 'Generated By',
                        r.generatedBy),
                    if (r.grade.isNotEmpty)
                      _detailRow(theme, Icons.school_outlined, 'Scope / Grade',
                          r.grade),
                    if (r.studentName.isNotEmpty)
                      _detailRow(theme, Icons.person_search_outlined, 'Student',
                          r.studentName),
                    if (r.pageCount != null)
                      _detailRow(theme, Icons.pages_outlined, 'Page Count',
                          '${r.pageCount} pages'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (r.status == 'Ready') ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Download PDF Report',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showSnack(context, 'Downloading ${r.title}…');
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share Analytical Report'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showSnack(context, 'Share link copied to clipboard');
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(
      ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon,
              size: 16,
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5)),
          const SizedBox(width: 10),
          Text('$label: ',
              style: TextStyle(
                  fontSize: 13,
                  color: theme.textTheme.bodySmall?.color
                      ?.withValues(alpha: 0.6))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _KPIBannerCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtext;
  final IconData icon;
  final Color accentColor;

  const _KPIBannerCard({
    required this.title,
    required this.value,
    required this.subtext,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: accentColor)),
                Text(title,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
                Text(subtext,
                    style: TextStyle(
                        fontSize: 10,
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.6))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── SKELETON ROW ────────────────────────────────────────────────────────────
class _SkeletonRow extends StatefulWidget {
  final ThemeData theme;
  const _SkeletonRow({required this.theme});

  @override
  State<_SkeletonRow> createState() => _SkeletonRowState();
}

class _SkeletonRowState extends State<_SkeletonRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.theme.cardColor;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 72,
        decoration: BoxDecoration(
          color: Color.lerp(base,
              widget.theme.dividerColor.withValues(alpha: 0.15), _anim.value),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

// Re-export for cross-use
class MayaFadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const MayaFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutQuart,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

class MayaHoverCard extends StatefulWidget {
  final Widget child;
  const MayaHoverCard({super.key, required this.child});

  @override
  State<MayaHoverCard> createState() => _MayaHoverCardState();
}

class _MayaHoverCardState extends State<MayaHoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        child: widget.child,
      ),
    );
  }
}
